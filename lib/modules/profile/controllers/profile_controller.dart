import 'package:get/get.dart';

import '../../../core/utils/snackbar_util.dart';
import '../../../data/local/local_submission.dart';
import '../../../services/auth_service.dart';
import '../../../services/local_storage_service.dart';

/// Business logic controller for compiling historical [LocalSubmission] entries.
///
/// Reads from Hive offline storage, filtered by the current [userId].
class ProfileController extends GetxController {
  /// Reactive list of all previously submitted questionnaire snapshots.
  final RxList<LocalSubmission> submissions = <LocalSubmission>[].obs;

  /// True while submissions are being read from local storage.
  final RxBool isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    fetchSubmissions();
  }

  /// Reads all [LocalSubmission] entries from Hive for the current user.
  void fetchSubmissions() {
    isLoading.value = true;
    try {
      final String uid = Get.find<AuthService>().currentUid;
      submissions.value = Get.find<LocalStorageService>().getSubmissions(uid);
    } catch (e) {
      SnackbarUtil.showError(message: 'Failed to load history: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
