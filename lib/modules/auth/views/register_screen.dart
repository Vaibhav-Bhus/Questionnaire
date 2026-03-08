import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../controllers/auth_controller.dart';

/// Screen responsible for registering a new user into the application using Firebase Auth.
class RegisterScreen extends GetView<AuthController> {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.registerTitle)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: controller.registerFormKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 48), // Padding from Top Nav
                  // Email Input Field
                  CustomTextField(
                    controller: controller.emailController,
                    labelText: AppStrings.emailLabel,
                    prefixIcon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                    validator: Validators.emailValidator,
                  ),
                  const SizedBox(height: 16),

                  // Password Input Field
                  CustomTextField(
                    controller: controller.passwordController,
                    labelText: AppStrings.passwordLabel,
                    prefixIcon: Icons.lock_outline,
                    obscureText: true,
                    validator: Validators.passwordValidator,
                  ),
                  const SizedBox(height: 16),

                  // Confirm Password Input Field
                  CustomTextField(
                    controller: controller.confirmPasswordController,
                    labelText: AppStrings.confirmPasswordLabel,
                    prefixIcon: Icons.lock_reset,
                    obscureText: true,
                    validator: Validators.passwordValidator,
                  ),
                  const SizedBox(height: 32),

                  // Register Action Button
                  Obx(
                    () => CustomButton(
                      text: AppStrings.registerTitle,
                      isLoading: controller.isLoading.value,
                      onPressed: controller.register,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Return to Login Navigation
                  TextButton(
                    onPressed: Get.back,
                    child: const Text(AppStrings.alreadyHaveAccount),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
