import '../../data/local/local_submission.dart';
import '../../data/models/questionnaire_model.dart';
import '../../data/models/user_model.dart';

/// Contract for Authentication and User Profile operations.
abstract class IAuthRepository {
  /// Sign in with Email and Password.
  Future<void> signIn(String email, String password);

  /// Create a new user account and persist profile metadata.
  Future<void> signUp(String email, String password, UserModel userModel);

  /// Global logout and cleanup.
  Future<void> signOut();
}

/// Contract for Questionnaire data fetching and submission logic.
abstract class IQuestionnaireRepository {
  /// Fetches questionnaires from Cloud with local Hive fallback.
  Future<List<QuestionnaireModel>> getQuestionnaires();

  /// Syncs cloud submissions to local storage for the given user.
  Future<void> syncSubmissions(String userId);

  /// Submits a new questionnaire response to Cloud and Local storage.
  Future<void> submitQuestionnaire(LocalSubmission submission);

  /// Retrieves local submission history for a specific user.
  List<LocalSubmission> getSubmissionHistory(String userId);

  /// Retrieves a specific local submission by ID and UserID.
  LocalSubmission? getSubmission(String userId, String questionnaireId);

  /// Retrieves IDs of all questionnaires already submitted by the user.
  Set<String> getSubmittedIds(String userId);
}
