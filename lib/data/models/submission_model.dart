/// Represents a completed questionnaire that a user submits to the cloud Database.
/// It encapsulates everything from the answers they chose to when and where they answered it.
class SubmissionModel {
  /// The unique identifier of this specific submission document inside Firestore.
  /// The unique identifier of this specific submission document inside Firestore.
  final String id;

  /// The UID of the authenticated user who submitted this.
  final String userUid;

  /// The ID of the questionnaire being submitted.
  final String questionnaireId;

  /// The human-readable title of the Questionnaire taking place.
  final String questionnaireTitle;

  /// A map linking the `Question ID` to the specific `Option Text` selected.
  final Map<String, String> answers;

  /// Geometric latitude matching where the submission took place.
  final double latitude;

  /// Geometric longitude matching where the submission took place.
  final double longitude;

  /// The precise server-side or localized DateTime when the user hit submit.
  final DateTime submittedAt;

  SubmissionModel({
    required this.id,
    required this.userUid,
    required this.questionnaireId,
    required this.questionnaireTitle,
    required this.answers,
    required this.latitude,
    required this.longitude,
    required this.submittedAt,
  });

  /// Converts this Submission Model instance into a string-keyed Dictionary (Map)
  /// specifically standardized for Firebase Firestore consumption.
  Map<String, dynamic> toMap() {
    return {
      'userUid': userUid,
      'questionnaireId': questionnaireId,
      'questionnaireTitle': questionnaireTitle,
      'answers': answers,
      'latitude': latitude,
      'longitude': longitude,
      'submittedAt': submittedAt.toIso8601String(),
    };
  }

  /// A factory constructor to cleanly parse Firestore response Maps and map them
  /// backward into strong-typed [SubmissionModel] class blueprints.
  factory SubmissionModel.fromMap(Map<String, dynamic> map, String id) {
    return SubmissionModel(
      id: id,
      userUid: map['userUid'] ?? '',
      questionnaireId: map['questionnaireId'] ?? '',
      questionnaireTitle: map['questionnaireTitle'] ?? '',
      answers: Map<String, String>.from(map['answers'] ?? {}),
      latitude: (map['latitude'] ?? 0.0) as double,
      longitude: (map['longitude'] ?? 0.0) as double,
      submittedAt:
          DateTime.tryParse(map['submittedAt'] ?? '') ?? DateTime.now(),
    );
  }
}
