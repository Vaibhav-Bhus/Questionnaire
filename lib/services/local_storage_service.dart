import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../data/local/hive_constants.dart';
import '../data/local/local_submission.dart';

/// A singleton GetX service wrapping two Hive boxes:
/// 1. `submissionsBox` — persists [LocalSubmission] entries per user action.
/// 2. `questionnairesBox` — caches Firestore questionnaire data for offline use.
///
/// All operations are synchronous once the boxes are open.
class LocalStorageService extends GetxService {
  late Box _submissionsBox;
  late Box _questionnairesBox;

  /// Opens both Hive boxes. Must be called during app init.
  Future<LocalStorageService> init() async {
    _submissionsBox = await Hive.openBox(HiveConstants.submissionsBox);
    _questionnairesBox = await Hive.openBox(HiveConstants.questionnairesBox);
    return this;
  }

  // ── Submission Methods ──────────────────────────────────────────────────────

  /// Returns all locally saved submissions for the specific [userId].
  /// Ordered by most recent first.
  List<LocalSubmission> getSubmissions(String userId) {
    // Safe: Hive returns dynamic — coerce via List.from to avoid CastError.
    final raw = _submissionsBox.get(
      HiveConstants.submissionsKey,
      defaultValue: <dynamic>[],
    );
    final list = raw is List ? List<dynamic>.from(raw) : <dynamic>[];
    return list
        .whereType<Map>()
        .map((e) => LocalSubmission.fromMap(e))
        // Filter by the current user ID
        .where((s) => s.userId == userId)
        .toList()
        .reversed
        .toList();
  }

  /// Persists a single [LocalSubmission] to the Hive submissions box.
  Future<void> saveSubmission(LocalSubmission submission) async {
    // Load current list safely — no bare `as` cast.
    final raw = _submissionsBox.get(
      HiveConstants.submissionsKey,
      defaultValue: <dynamic>[],
    );
    final existing = raw is List ? List<dynamic>.from(raw) : <dynamic>[];
    existing.add(submission.toMap());
    await _submissionsBox.put(HiveConstants.submissionsKey, existing);
  }

  /// Synchronizes local submissions with cloud data for the specific [userId].
  /// Overwrites local records matching the cloud IDs to ensure the latest answers are present.
  Future<void> syncSubmissions(
    String userId,
    List<LocalSubmission> cloudSubmissions,
  ) async {
    final raw = _submissionsBox.get(
      HiveConstants.submissionsKey,
      defaultValue: <dynamic>[],
    );
    final existing = raw is List ? List<dynamic>.from(raw) : <dynamic>[];

    // Remove old local entries for the current user and replace with fresh cloud data
    existing.removeWhere((e) {
      final map = e as Map;
      return map['userId'] == userId;
    });

    for (final submission in cloudSubmissions) {
      existing.add(submission.toMap());
    }

    await _submissionsBox.put(HiveConstants.submissionsKey, existing);
  }

  /// Returns a [Set] of questionnaire IDs the user has already submitted.
  Set<String> submittedQuestionnaireIds(String userId) {
    return getSubmissions(userId).map((s) => s.questionnaireId).toSet();
  }

  /// Returns the [LocalSubmission] for a given questionnaire, or `null` if not found.
  LocalSubmission? getSubmissionForQuestionnaire(
    String userId,
    String questionnaireId,
  ) {
    return getSubmissions(
      userId,
    ).where((s) => s.questionnaireId == questionnaireId).firstOrNull;
  }

  /// Total submission count for the user — used for Profile display.
  int getSubmissionCount(String userId) => getSubmissions(userId).length;

  // ── Questionnaire Cache Methods ──────────────────────────────────────────────

  /// Stores a list of raw questionnaire Maps from Firestore for offline use.
  Future<void> cacheQuestionnaires(List<Map<String, dynamic>> data) async {
    await _questionnairesBox.put(HiveConstants.questionnairesKey, data);
  }

  /// Retrieves cached questionnaire Maps. Returns empty list when no cache exists.
  List<Map<String, dynamic>> getCachedQuestionnaires() {
    final raw = _questionnairesBox.get(
      HiveConstants.questionnairesKey,
      defaultValue: <dynamic>[],
    );
    if (raw is! List) return [];
    // Convert each entry via Map.from — avoids type errors on Hive-stored maps.
    return List<dynamic>.from(
      raw,
    ).whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
  }

  /// `true` if there is at least one questionnaire in the local cache.
  bool get hasQuestionnairesCache => getCachedQuestionnaires().isNotEmpty;

  /// Removes all local data for a specific user and clears the questionnaire cache.
  Future<void> clearUserData(String userId) async {
    // 1. Clear user-specific submissions
    final raw = _submissionsBox.get(
      HiveConstants.submissionsKey,
      defaultValue: <dynamic>[],
    );
    final existing = raw is List ? List<dynamic>.from(raw) : <dynamic>[];

    existing.removeWhere((e) {
      final map = e as Map;
      return map['userId'] == userId;
    });

    await _submissionsBox.put(HiveConstants.submissionsKey, existing);

    // 2. Clear global questionnaires cache for a clean state
    await _questionnairesBox.clear();
  }
}
