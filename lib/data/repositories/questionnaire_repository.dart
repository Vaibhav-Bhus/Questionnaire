import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../core/constants/app_assets.dart';
import '../../core/constants/firebase_constants.dart';
import '../../core/repositories/repository_interfaces.dart';
import '../../data/local/local_submission.dart';
import '../../data/models/questionnaire_model.dart';
import '../../data/models/submission_model.dart';
import '../../services/local_storage_service.dart';
import '../../services/network_service.dart';

/// Concrete Repository handling cloud-to-local synchronization and data persistence
/// for questionnaires and submissions.
class QuestionnaireRepository implements IQuestionnaireRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final LocalStorageService _localStorage = Get.find<LocalStorageService>();
  final NetworkService _network = Get.find<NetworkService>();

  @override
  Future<List<QuestionnaireModel>> getQuestionnaires() async {
    // 1. Always serve from local/cache/asset FIRST for maximum performance.
    final localQuestionnaires = await _loadFromCache();

    // 2. Trigger background sync to refresh the cache for the NEXT view.
    // We do NOT await this, adhering to the "Serve from local first" requirement.
    _syncWithCloudInBackground();

    return localQuestionnaires;
  }

  /// Silently refreshes the local cache from Firestore if online.
  Future<void> _syncWithCloudInBackground() async {
    try {
      final bool online = await _network.isConnected;
      if (!online) return;

      final snapshot = await _firestore
          .collection(FirebaseConstants.questionnairesCollection)
          .get()
          .timeout(const Duration(seconds: 10));

      if (snapshot.docs.isNotEmpty) {
        await _localStorage.cacheQuestionnaires(
          snapshot.docs
              .map((doc) => <String, dynamic>{...doc.data(), 'id': doc.id})
              .toList(),
        );
      }
    } catch (e) {
      Get.printInfo(info: '[QuestionnaireRepository] BG Sync failed: $e');
    }
  }

  Future<List<QuestionnaireModel>> _loadFromCache() async {
    try {
      final cached = _localStorage.getCachedQuestionnaires();
      if (cached.isNotEmpty) {
        return cached.map((m) => QuestionnaireModel.fromJson(m)).toList();
      }

      // Last Resort: If cache is empty (first run offline), load from bundled asset
      Get.printInfo(
        info: '[QuestionnaireRepository] Cache empty, falling back to assets',
      );
      final String jsonString = await rootBundle.loadString(AppAssets.dataJson);
      final List<dynamic> rawList = json.decode(jsonString) as List<dynamic>;

      final models = rawList.map((e) {
        final data = Map<String, dynamic>.from(e as Map);
        return QuestionnaireModel.fromJson(data);
      }).toList();

      return models;
    } catch (e) {
      Get.printError(
        info: '[QuestionnaireRepository] Cache/Asset load error: $e',
      );
      return [];
    }
  }

  @override
  Future<void> syncSubmissions(String userId) async {
    final bool online = await _network.isConnected;
    if (!online || userId.isEmpty) return;

    try {
      final snapshot = await _firestore
          .collection(FirebaseConstants.submissionsCollection)
          .where('userUid', isEqualTo: userId)
          .get()
          .timeout(const Duration(seconds: 5));

      if (snapshot.docs.isNotEmpty) {
        final List<LocalSubmission> cloudData = snapshot.docs.map((doc) {
          final data = doc.data();
          return LocalSubmission(
            id: doc.id,
            userId: userId,
            questionnaireId: data['questionnaireId'] ?? '',
            questionnaireTitle: data['questionnaireTitle'] ?? '',
            submittedAt: data['submittedAt']?.toString() ?? '',
            latitude: (data['latitude'] as num?)?.toDouble() ?? 0.0,
            longitude: (data['longitude'] as num?)?.toDouble() ?? 0.0,
            answers: Map<String, String>.from(data['answers'] ?? {}),
          );
        }).toList();

        await _localStorage.syncSubmissions(userId, cloudData);
      }
    } catch (_) {
      // Slient fail for sync - fallback to existing local storage
    }
  }

  @override
  Future<void> submitQuestionnaire(LocalSubmission submission) async {
    // 1. Local Persistence (FIRST: ensures immediate UI update & offline reliability)
    await _localStorage.saveSubmission(submission);

    // 2. Cloud Submission (Try to upload to Firestore ONLY if online)
    try {
      final bool online = await _network.isConnected;
      if (!online) {
        Get.printInfo(
          info: '[QuestionnaireRepository] Offline: Skipping cloud sync',
        );
        return;
      }

      final cloudModel = SubmissionModel(
        id: submission.id,
        userUid: submission.userId,
        questionnaireId: submission.questionnaireId,
        questionnaireTitle: submission.questionnaireTitle,
        answers: submission.answers,
        latitude: submission.latitude,
        longitude: submission.longitude,
        submittedAt: DateTime.parse(submission.submittedAt),
      );

      await _firestore
          .collection(FirebaseConstants.submissionsCollection)
          .doc(submission.id)
          .set(cloudModel.toMap())
          .timeout(const Duration(seconds: 10)); // Prevent infinite hang
    } catch (e) {
      Get.printInfo(
        info:
            '[QuestionnaireRepository] Cloud submission failed/timed out (saved locally): $e',
      );
      // We don't throw here so the UI can continue, but we've successfully saved locally.
    }
  }

  @override
  List<LocalSubmission> getSubmissionHistory(String userId) {
    return _localStorage.getSubmissions(userId);
  }

  @override
  LocalSubmission? getSubmission(String userId, String questionnaireId) {
    return _localStorage.getSubmissionForQuestionnaire(userId, questionnaireId);
  }

  @override
  Set<String> getSubmittedIds(String userId) {
    return _localStorage.submittedQuestionnaireIds(userId);
  }
}
