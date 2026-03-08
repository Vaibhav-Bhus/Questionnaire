/// Contains all the static strings used across the application.
/// Centralizing these allows for easier localization in the future.
class AppStrings {
  // General
  static const String appName = 'Questionnaire';
  static const String error = 'Error';
  static const String success = 'Success';
  static const String submit = 'Submit';
  static const String loading = 'Loading...';

  // Auth Screen
  static const String loginTitle = 'Login';
  static const String registerTitle = 'Register';
  static const String emailLabel = 'Email';
  static const String passwordLabel = 'Password';
  static const String confirmPasswordLabel = 'Confirm Password';
  static const String dontHaveAccount = 'Don\'t have an account? Register';
  static const String alreadyHaveAccount = 'Already have an account? Login';

  // Validation Messages
  static const String emailEmptyError = 'Email cannot be empty';
  static const String emailInvalidError = 'Enter a valid email address';
  static const String passwordEmptyError = 'Password cannot be empty';
  static const String passwordLengthError =
      'Password must be at least 6 characters long';
  static const String passwordsDoNotMatchError = 'Passwords do not match';

  // Home Screen
  static const String homeTitle = 'Questionnaires';
  static const String noQuestionnaires = 'No questionnaires available.';
  static const String fetchError = 'Failed to load questionnaires.';

  // Questionnaire Screen
  static const String incompleteSubmissionTitle = 'Incomplete';
  static const String incompleteSubmissionMessage =
      'Please answer all questions before submitting.';
  static const String successfulSubmissionMessage =
      'Questionnaire submitted successfully!';

  // Profile Screen
  static const String profileTitle = 'Profile & History';
  static const String unknownUser = 'Unknown User';
  static const String totalSubmissions = 'Total Submissions: ';
  static const String noSubmissions = 'No submissions yet.';

  // Network Errors
  static const String noInternetTitle = 'No Internet';
  static const String noInternetMessage =
      'Submission requires an active internet connection. Please check your network and try again.';

  // Submitted State
  static const String alreadySubmittedLabel = 'Already Submitted';
  static const String submittedBadge = 'Submitted ✓';
  static const String viewAnswersHint = 'Tap to view your answers';
}
