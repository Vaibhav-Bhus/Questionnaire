import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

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
    final bool online = await _network.isConnected;

    if (online) {
      try {
        final snapshot = await _firestore
            .collection(FirebaseConstants.questionnairesCollection)
            .get()
            .timeout(const Duration(seconds: 10));

        final models = snapshot.docs.map((doc) {
          return QuestionnaireModel.fromJson(<String, dynamic>{
            ...doc.data(),
            'id': doc.id,
          });
        }).toList();

        // Cache for offline use
        await _localStorage.cacheQuestionnaires(
          snapshot.docs
              .map((doc) => <String, dynamic>{...doc.data(), 'id': doc.id})
              .toList(),
        );

        return models;
      } catch (_) {
        return _loadFromCache();
      }
    } else {
      return _loadFromCache();
    }
  }

  List<QuestionnaireModel> _loadFromCache() {
    final cached = _localStorage.getCachedQuestionnaires();
    return cached.map((m) => QuestionnaireModel.fromJson(m)).toList();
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
    // 1. Cloud Submission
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
        .set(cloudModel.toMap());

    // 2. Local Persistence
    await _localStorage.saveSubmission(submission);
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
