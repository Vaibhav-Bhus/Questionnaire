import '../constants/app_strings.dart';

/// Provides reusable static form validation methods used across auth screens.
/// All validation messages are sourced from [AppStrings] for centralized control.
class Validators {
  static String? emailValidator(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.emailEmptyError;
    }
    if (!RegExp(
      r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+",
    ).hasMatch(value)) {
      return AppStrings.emailInvalidError;
    }
    return null;
  }

  static String? passwordValidator(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.passwordEmptyError;
    }
    if (value.length < 6) {
      return AppStrings.passwordLengthError;
    }
    return null;
  }
}
