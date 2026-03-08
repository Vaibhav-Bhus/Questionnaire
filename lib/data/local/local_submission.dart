/// A lightweight, serializable snapshot of a questionnaire submission.
///
/// Stored locally in Hive. Holds the minimal data needed for the Profile history,
/// the submitted answers (for view-only replay), and the questionnaire ID (for
/// duplicate-submission detection on the Home screen).
class LocalSubmission {
  /// Unique Firestore document ID for cross-referencing.
  final String id;

  /// The Unique ID of the user who made the submission.
  final String userId;

  /// The Firestore document ID of the parent questionnaire (e.g. `q_flutter_basics`).
  /// Used to detect whether a questionnaire has already been submitted.
  final String questionnaireId;

  /// The human-readable title shown in the Profile history list.
  final String questionnaireTitle;

  /// ISO-8601 datetime string of the submission moment.
  final String submittedAt;

  /// Geographic latitude at the time of submission.
  final double latitude;

  /// Geographic longitude at the time of submission.
  final double longitude;

  /// The exact answers the user selected: questionId → optionText.
  /// Stored so the questionnaire can be replayed in read-only mode.
  final Map<String, String> answers;

  LocalSubmission({
    required this.id,
    required this.userId,
    required this.questionnaireId,
    required this.questionnaireTitle,
    required this.submittedAt,
    required this.latitude,
    required this.longitude,
    required this.answers,
  });

  /// Serialises this model into a raw Map for Hive storage.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'questionnaireId': questionnaireId,
      'questionnaireTitle': questionnaireTitle,
      'submittedAt': submittedAt,
      'latitude': latitude,
      'longitude': longitude,
      'answers': answers,
    };
  }

  /// Reconstructs a [LocalSubmission] from a raw Hive Map.
  factory LocalSubmission.fromMap(Map<dynamic, dynamic> map) {
    return LocalSubmission(
      id: map['id'] as String? ?? '',
      userId: map['userId'] as String? ?? '',
      questionnaireId: map['questionnaireId'] as String? ?? '',
      questionnaireTitle: map['questionnaireTitle'] as String? ?? '',
      submittedAt: map['submittedAt'] as String? ?? '',
      latitude: (map['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (map['longitude'] as num?)?.toDouble() ?? 0.0,
      answers: Map<String, String>.from(map['answers'] as Map? ?? {}),
    );
  }

  /// Parses [submittedAt] back into a [DateTime].
  DateTime get submittedAtDateTime =>
      DateTime.tryParse(submittedAt) ?? DateTime.now();
}
