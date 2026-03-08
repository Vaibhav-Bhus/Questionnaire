import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/repositories/repository_interfaces.dart';
import '../../../core/utils/snackbar_util.dart';
import '../../../data/local/local_submission.dart';
import '../../../data/models/questionnaire_model.dart';
import '../../../services/auth_service.dart';
import '../../../services/location_service.dart';
import '../../home/controllers/home_controller.dart';

/// Business logic for answering and submitting a questionnaire.
///
/// Refactored to depend on [IQuestionnaireRepository] (DIP).
class QuestionnaireController extends GetxController {
  final IQuestionnaireRepository _questionnaireRepo;

  QuestionnaireController({IQuestionnaireRepository? questionnaireRepo})
    : _questionnaireRepo =
          questionnaireRepo ?? Get.find<IQuestionnaireRepository>();

  late final QuestionnaireModel questionnaire;
  final RxBool isAlreadySubmitted = false.obs;
  final RxMap<String, String> selectedAnswers = <String, String>{}.obs;
  final RxBool isSubmitting = false.obs;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>;
    questionnaire = args['questionnaire'] as QuestionnaireModel;
    isAlreadySubmitted.value = args['isAlreadySubmitted'] as bool? ?? false;

    if (isAlreadySubmitted.value) {
      final String uid = Get.find<AuthService>().currentUid;
      final previous = _questionnaireRepo.getSubmission(uid, questionnaire.id);
      if (previous != null) {
        selectedAnswers.addAll(previous.answers);
      }
    }
  }

  void selectOption(String questionId, String optionText) {
    if (!isAlreadySubmitted.value) {
      selectedAnswers[questionId] = optionText;
    }
  }

  Future<void> submit() async {
    if (isAlreadySubmitted.value) return;

    if (selectedAnswers.length != questionnaire.questions.length) {
      SnackbarUtil.showWarning(
        title: AppStrings.incompleteSubmissionTitle,
        message: AppStrings.incompleteSubmissionMessage,
      );
      return;
    }

    isSubmitting.value = true;

    try {
      final Position? position = await Get.find<LocationService>()
          .getCurrentLocation();

      final String submissionId = DateTime.now().millisecondsSinceEpoch
          .toString();
      final double lat = position?.latitude ?? 0.0;
      final double lng = position?.longitude ?? 0.0;
      final DateTime now = DateTime.now();
      final String uid = Get.find<AuthService>().currentUid;

      final localSubmission = LocalSubmission(
        id: submissionId,
        userId: uid,
        questionnaireId: questionnaire.id,
        questionnaireTitle: questionnaire.title,
        submittedAt: now.toIso8601String(),
        latitude: lat,
        longitude: lng,
        answers: Map<String, String>.from(selectedAnswers),
      );

      // Delegate all persistence to Repository
      await _questionnaireRepo.submitQuestionnaire(localSubmission);

      Get.find<HomeController>().refreshSubmittedIds();
      isAlreadySubmitted.value = true;

      SnackbarUtil.showSuccess(
        title: AppStrings.success,
        message: AppStrings.successfulSubmissionMessage,
      );
    } catch (e) {
      SnackbarUtil.showError(
        title: AppStrings.error,
        message: 'Failed to submit: $e',
      );
    } finally {
      isSubmitting.value = false;
    }
  }
}
