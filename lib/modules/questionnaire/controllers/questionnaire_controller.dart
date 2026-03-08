import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/constants/firebase_constants.dart';
import '../../../core/utils/snackbar_util.dart';
import '../../../data/local/local_submission.dart';
import '../../../data/models/questionnaire_model.dart';
import '../../../data/models/submission_model.dart';
import '../../../services/auth_service.dart';
import '../../../services/local_storage_service.dart';
import '../../../services/location_service.dart';
import '../../../services/network_service.dart';
import '../../home/controllers/home_controller.dart';

/// Business logic for an active or previously-submitted [QuestionnaireModel].
class QuestionnaireController extends GetxController {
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
      final previous = Get.find<LocalStorageService>()
          .getSubmissionForQuestionnaire(uid, questionnaire.id);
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

    final bool online = await Get.find<NetworkService>().isConnected;
    if (!online) {
      SnackbarUtil.showWarning(
        title: AppStrings.noInternetTitle,
        message: AppStrings.noInternetMessage,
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

      final submission = SubmissionModel(
        id: submissionId,
        userUid: uid,
        questionnaireId: questionnaire.id,
        questionnaireTitle: questionnaire.title,
        answers: selectedAnswers,
        latitude: lat,
        longitude: lng,
        submittedAt: now,
      );

      await FirebaseFirestore.instance
          .collection(FirebaseConstants.submissionsCollection)
          .doc(submissionId)
          .set(submission.toMap());

      await Get.find<LocalStorageService>().saveSubmission(
        LocalSubmission(
          id: submissionId,
          userId: uid,
          questionnaireId: questionnaire.id,
          questionnaireTitle: questionnaire.title,
          submittedAt: now.toIso8601String(),
          latitude: lat,
          longitude: lng,
          answers: Map<String, String>.from(selectedAnswers),
        ),
      );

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
