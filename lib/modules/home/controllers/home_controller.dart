import 'package:get/get.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/repositories/repository_interfaces.dart';
import '../../../core/utils/snackbar_util.dart';
import '../../../data/models/questionnaire_model.dart';
import '../../../services/auth_service.dart';
import '../../../services/seeder_service.dart';

/// Controller governing the [HomeScreen].
///
/// Refactored to depend on [IQuestionnaireRepository] (DIP).
class HomeController extends GetxController {
  final IQuestionnaireRepository _questionnaireRepo;

  HomeController({IQuestionnaireRepository? questionnaireRepo})
    : _questionnaireRepo =
          questionnaireRepo ?? Get.find<IQuestionnaireRepository>();

  /// Reactive list of questionnaires.
  final RxList<QuestionnaireModel> questionnaires = <QuestionnaireModel>[].obs;

  /// IDs of questionnaires already submitted by the current user.
  final RxSet<String> submittedIds = <String>{}.obs;

  /// Global loading state.
  final RxBool isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    _init();
  }

  Future<void> _init() async {
    try {
      // Step 1: Pre-seed check (handled by separate service)
      try {
        await Get.find<SeederService>().seedQuestionnairesIfNeeded();
      } catch (_) {}

      // Step 2: Fetch questionnaire list via Repository
      questionnaires.value = await _questionnaireRepo.getQuestionnaires();

      // Step 3: Sync submissions from Cloud to Local
      final String uid = Get.find<AuthService>().currentUid;
      if (uid.isNotEmpty) {
        await _questionnaireRepo.syncSubmissions(uid);
      }

      // Step 4: Refresh the badge state
      _loadSubmittedIds();
    } catch (e) {
      if (questionnaires.isEmpty) {
        SnackbarUtil.showError(message: AppStrings.fetchError);
      }
    } finally {
      isLoading.value = false;
    }
  }

  /// Loads locally stored submitted questionnaire IDs.
  void _loadSubmittedIds() {
    final String uid = Get.find<AuthService>().currentUid;
    if (uid.isNotEmpty) {
      submittedIds
        ..clear()
        ..addAll(_questionnaireRepo.getSubmittedIds(uid));
    }
  }

  /// Triggered after a successful submission.
  void refreshSubmittedIds() => _loadSubmittedIds();
}
