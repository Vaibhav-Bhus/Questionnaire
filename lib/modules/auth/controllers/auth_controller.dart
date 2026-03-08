import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/repositories/repository_interfaces.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/utils/snackbar_util.dart';
import '../../../data/models/user_model.dart';

/// Controller handling UI state and flow for Authentication.
///
/// Refactored to depend on [IAuthRepository] (DIP).
class AuthController extends GetxController {
  final IAuthRepository _authRepo;

  AuthController({IAuthRepository? authRepo})
    : _authRepo = authRepo ?? Get.find<IAuthRepository>();

  // Form Keys for UI Validation
  final GlobalKey<FormState> loginFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> registerFormKey = GlobalKey<FormState>();

  // Text Controllers
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  // Reactive Loading State
  final RxBool isLoading = false.obs;

  /// Attempts to sign the user in.
  Future<void> login() async {
    if (loginFormKey.currentState?.validate() ?? false) {
      isLoading.value = true;
      try {
        await _authRepo.signIn(
          emailController.text.trim(),
          passwordController.text,
        );

        // Dismiss keyboard to prevent "TextEditingController used after disposed" race condition
        FocusManager.instance.primaryFocus?.unfocus();

        Get.offAllNamed(Routes.home);
      } catch (e) {
        _showErrorSnackbar(e.toString());
      } finally {
        if (!isClosed) {
          isLoading.value = false;
        }
      }
    }
  }

  /// Registers a new user.
  Future<void> register() async {
    if (registerFormKey.currentState?.validate() ?? false) {
      if (passwordController.text != confirmPasswordController.text) {
        _showErrorSnackbar(AppStrings.passwordsDoNotMatchError);
        return;
      }

      isLoading.value = true;
      try {
        final String email = emailController.text.trim();
        final String password = passwordController.text;

        await _authRepo.signUp(
          email,
          password,
          UserModel(id: '', email: email), // ID handled by repo
        );

        SnackbarUtil.showSuccess(message: AppStrings.success);

        // Explicitly sign out to satisfy the redirect-to-login requirement
        await _authRepo.signOut();

        // Safe cleanup of fields before returning to login
        emailController.clear();
        passwordController.clear();
        confirmPasswordController.clear();

        // Dismiss keyboard
        FocusManager.instance.primaryFocus?.unfocus();

        // Use back to return to the existing LoginScreen instance, avoiding key duplication
        Get.back();
      } catch (e) {
        _showErrorSnackbar(e.toString());
      } finally {
        if (!isClosed) {
          isLoading.value = false;
        }
      }
    }
  }

  void _showErrorSnackbar(String message) {
    // Strip Firebase prefix if present for cleaner UI
    final cleanMessage = message.contains(']')
        ? message.split(']').last.trim()
        : message;
    SnackbarUtil.showError(message: cleanMessage);
  }

  void navigateToRegister() => Get.toNamed(Routes.register);

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}
