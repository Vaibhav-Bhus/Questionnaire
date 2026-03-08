import 'package:get/get.dart';

import '../../../core/repositories/repository_interfaces.dart';
import '../../../core/utils/snackbar_util.dart';
import '../../../data/local/local_submission.dart';
import '../../../services/auth_service.dart';

/// Controller for the user profile and historical submissions.
///
/// Refactored to depend on [IQuestionnaireRepository] (DIP).
class ProfileController extends GetxController {
  final IQuestionnaireRepository _questionnaireRepo;

  ProfileController({IQuestionnaireRepository? questionnaireRepo})
    : _questionnaireRepo =
          questionnaireRepo ?? Get.find<IQuestionnaireRepository>();

  final RxList<LocalSubmission> submissions = <LocalSubmission>[].obs;
  final RxBool isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    fetchSubmissions();
  }

  void fetchSubmissions() {
    isLoading.value = true;
    try {
      final String uid = Get.find<AuthService>().currentUid;
      submissions.value = _questionnaireRepo.getSubmissionHistory(uid);
    } catch (e) {
      SnackbarUtil.showError(message: 'Failed to load history: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
