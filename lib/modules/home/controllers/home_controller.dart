import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/constants/firebase_constants.dart';
import '../../../core/utils/snackbar_util.dart';
import '../../../data/local/local_submission.dart';
import '../../../data/models/questionnaire_model.dart';
import '../../../services/auth_service.dart';
import '../../../services/local_storage_service.dart';
import '../../../services/network_service.dart';
import '../../../services/seeder_service.dart';

/// Controller governing the [HomeScreen].
///
/// Data flow on init:
/// 1. Seed Firestore with questionnaires if collection is empty (non-blocking).
/// 2. Try to fetch questionnaires from Firestore; fall back to local Hive cache.
/// 3. Sync the current user's submissions from Firestore to Hive (for badges/offline).
/// 4. Load submitted IDs from Hive for the "Submitted ✓" badges.
class HomeController extends GetxController {
  /// Reactive list of questionnaires shown in the Home list.
  final RxList<QuestionnaireModel> questionnaires = <QuestionnaireModel>[].obs;

  /// Set of questionnaire IDs already submitted by the current user.
  final RxSet<String> submittedIds = <String>{}.obs;

  /// True while the questionnaire list or submission sync is in progress.
  final RxBool isLoading = true.obs;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  void onInit() {
    super.onInit();
    _init();
  }

  Future<void> _init() async {
    try {
      // Step 1: Seed Firestore on first launch (no-op if already seeded).
      try {
        await Get.find<SeederService>().seedQuestionnairesIfNeeded();
      } catch (_) {}

      // Step 2: Fetch questionnaire list
      await _fetchQuestionnaires();

      // Step 3: Sync existing submissions from Cloud to Local Hive.
      // This ensures that even on a new device, the "Submitted" status is restored.
      await _syncSubmissionsFromCloud();

      // Step 4: Update submitted-badge state from Hive (now synced)
      _loadSubmittedIds();
    } finally {
      isLoading.value = false;
    }
  }

  /// Syncs the current user's historical submissions from Firestore into Hive.
  Future<void> _syncSubmissionsFromCloud() async {
    try {
      final String uid = Get.find<AuthService>().currentUid;
      if (uid.isEmpty) return;

      final bool online = await Get.find<NetworkService>().isConnected;
      if (!online) return;

      // Fetch all submissions for the current user
      final snapshot = await _firestore
          .collection(FirebaseConstants.submissionsCollection)
          .where('userUid', isEqualTo: uid)
          .get()
          .timeout(const Duration(seconds: 5));

      if (snapshot.docs.isNotEmpty) {
        final List<LocalSubmission> cloudData = snapshot.docs.map((doc) {
          final data = doc.data();
          return LocalSubmission(
            id: doc.id,
            userId: uid,
            questionnaireId: data['questionnaireId'] ?? '',
            questionnaireTitle: data['questionnaireTitle'] ?? '',
            submittedAt: data['submittedAt']?.toString() ?? '',
            latitude: (data['latitude'] as num?)?.toDouble() ?? 0.0,
            longitude: (data['longitude'] as num?)?.toDouble() ?? 0.0,
            answers: Map<String, String>.from(data['answers'] ?? {}),
          );
        }).toList();

        // Update local Hive store with these cloud records
        await Get.find<LocalStorageService>().syncSubmissions(uid, cloudData);
      }
    } catch (e) {
      // Non-fatal: sync failure means user just uses existing local cache (if any)
      debugPrint('[HomeController] Sync failed: $e');
    }
  }

  /// Loads locally stored submitted questionnaire IDs from Hive (scoped to current user).
  void _loadSubmittedIds() {
    final String uid = Get.find<AuthService>().currentUid;
    submittedIds
      ..clear()
      ..addAll(Get.find<LocalStorageService>().submittedQuestionnaireIds(uid));
  }

  /// Called by [QuestionnaireController] after a successful submission.
  void refreshSubmittedIds() => _loadSubmittedIds();

  /// Fetches questionnaires from Firestore; falls back to Hive cache.
  Future<void> _fetchQuestionnaires() async {
    try {
      final bool online = await Get.find<NetworkService>().isConnected;

      if (online) {
        final snapshot = await _firestore
            .collection(FirebaseConstants.questionnairesCollection)
            .get()
            .timeout(const Duration(seconds: 10));

        final models = snapshot.docs
            .map(
              (doc) => QuestionnaireModel.fromJson(<String, dynamic>{
                ...doc.data(),
                'id': doc.id,
              }),
            )
            .toList();

        questionnaires.value = models;

        await Get.find<LocalStorageService>().cacheQuestionnaires(
          snapshot.docs
              .map((doc) => <String, dynamic>{...doc.data(), 'id': doc.id})
              .toList(),
        );
      } else {
        _loadFromCache();
      }
    } catch (e) {
      _loadFromCache();
      if (questionnaires.isEmpty) {
        SnackbarUtil.showError(message: AppStrings.fetchError);
      }
    }
  }

  void _loadFromCache() {
    final cached = Get.find<LocalStorageService>().getCachedQuestionnaires();
    if (cached.isNotEmpty) {
      questionnaires.value = cached
          .map((m) => QuestionnaireModel.fromJson(m))
          .toList();
    }
  }
}
