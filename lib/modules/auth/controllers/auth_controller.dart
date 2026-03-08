import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/constants/firebase_constants.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/utils/snackbar_util.dart';
import '../../../data/models/user_model.dart';

/// Controller handling the Business Logic for Authentication.
///
/// Interacts directly with [FirebaseAuth] and [FirebaseFirestore].
/// Maintains the loading state and executes UI navigation / alerts.
class AuthController extends GetxController {
  // Form Keys for UI Validation
  final GlobalKey<FormState> loginFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> registerFormKey = GlobalKey<FormState>();

  // Text Controllers
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  // Firebase Instances
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Reactive Loading State
  final RxBool isLoading = false.obs;

  /// Attempts to sign the user in with Firebase Authentication.
  /// Validates the form state first. Shows Snackbars on success or failure.
  Future<void> login() async {
    if (loginFormKey.currentState?.validate() ?? false) {
      isLoading.value = true;
      try {
        await _auth.signInWithEmailAndPassword(
          email: emailController.text.trim(),
          password: passwordController.text,
        );
        Get.offAllNamed(Routes.home);
      } on FirebaseAuthException catch (e) {
        _showErrorSnackbar(e.message ?? AppStrings.error);
      } catch (e) {
        _showErrorSnackbar(AppStrings.error);
      } finally {
        if (!isClosed) {
          isLoading.value = false;
        }
      }
    }
  }

  /// Registers a new user with Firebase Auth.
  /// If successful, persists default user metadata into Firestore utilizing the UID as the Document ID.
  Future<void> register() async {
    if (registerFormKey.currentState?.validate() ?? false) {
      if (passwordController.text != confirmPasswordController.text) {
        _showErrorSnackbar(AppStrings.passwordsDoNotMatchError);
        return;
      }

      isLoading.value = true;
      try {
        final UserCredential userCredential = await _auth
            .createUserWithEmailAndPassword(
              email: emailController.text.trim(),
              password: passwordController.text,
            );

        final User? user = userCredential.user;
        if (user != null) {
          final UserModel userModel = UserModel(
            id: user.uid,
            email: user.email ?? '',
          );

          await _firestore
              .collection(FirebaseConstants.usersCollection)
              .doc(user.uid)
              .set(userModel.toMap());

          SnackbarUtil.showSuccess(message: AppStrings.success);

          // After registration, Firebase automatically signs in the user.
          // Since we want to redirect to the Login screen (task requirement),
          // we must explicitly sign out to prevent auto-login on restart.
          await _auth.signOut();

          // Task requirement: on register success → navigate to Login screen.
          Get.offAllNamed(Routes.login);
        }
      } on FirebaseAuthException catch (e) {
        _showErrorSnackbar(e.message ?? AppStrings.error);
      } catch (e) {
        _showErrorSnackbar(AppStrings.error);
      } finally {
        // If we navigated away, the controller might already be disposing.
        // Rx variables are safe, but it's good practice to guard.
        if (!isClosed) {
          isLoading.value = false;
        }
      }
    }
  }

  /// Private helper method to handle recurring error snackbar visuals.
  void _showErrorSnackbar(String message) {
    SnackbarUtil.showError(message: message);
  }

  /// Routes the user to the Registration form screen.
  void navigateToRegister() {
    Get.toNamed(Routes.register);
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}
