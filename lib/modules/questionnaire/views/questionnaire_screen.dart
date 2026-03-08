// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/custom_button.dart';
import '../controllers/questionnaire_controller.dart';

/// Renders the questionnaire questions.
///
/// Uses a single top-level [Obx] that observes [QuestionnaireController.isAlreadySubmitted],
/// [QuestionnaireController.isSubmitting], and [QuestionnaireController.selectedAnswers].
/// When [isAlreadySubmitted] becomes `true` (either on entry or after submit),
/// the screen transitions smoothly to read-only mode without navigating away.
class QuestionnaireScreen extends GetView<QuestionnaireController> {
  const QuestionnaireScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(controller.questionnaire.title)),
      body: Obx(() {
        // Observe all reactive state in one Obx to avoid nesting issues.
        final bool submitted = controller.isAlreadySubmitted.value;
        final bool submitting = controller.isSubmitting.value;

        // Show full-screen spinner while submitting
        if (submitting) {
          return const Center(child: CircularProgressIndicator());
        }

        return Column(
          children: [
            // ── Already Submitted Banner ──────────────────────────────────
            if (submitted)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                color: AppColors.success.withValues(alpha: 0.1),
                child: Row(
                  children: const [
                    Icon(
                      Icons.check_circle,
                      color: AppColors.success,
                      size: 18,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'You have already submitted this questionnaire. '
                        'Showing your previous answers.',
                        style: TextStyle(
                          color: AppColors.success,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            // ── Description Header ────────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(16.0),
              width: double.infinity,
              color: AppColors.surface,
              child: Text(
                controller.questionnaire.description,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            // ── Questions List ────────────────────────────────────────────
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                itemCount: controller.questionnaire.questions.length,
                itemBuilder: (context, index) {
                  final question = controller.questionnaire.questions[index];

                  return Card(
                    elevation: 1,
                    margin: const EdgeInsets.symmetric(
                      vertical: 8.0,
                      horizontal: 4.0,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${index + 1}. ${question.text}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Options — wrapped in Obx so changes to selectedAnswers
                          // trigger a rebuild of the specific radio group.
                          ...question.options.map((option) {
                            return Obx(
                              () => RadioListTile<String>(
                                title: Text(option.text),
                                value: option.text,
                                groupValue:
                                    controller.selectedAnswers[question.id],
                                activeColor: submitted
                                    ? AppColors.success
                                    : AppColors.primary,
                                contentPadding: EdgeInsets.zero,
                                onChanged: submitted
                                    ? null
                                    : (value) {
                                        if (value != null) {
                                          controller.selectOption(
                                            question.id,
                                            value,
                                          );
                                        }
                                      },
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            // ── Submit / Already Submitted Footer ─────────────────────────
            Container(
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: AppColors.surface,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    offset: const Offset(0, -2),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: CustomButton(
                // Switches label and disables tap when in read-only mode.
                text: submitted
                    ? AppStrings.alreadySubmittedLabel
                    : AppStrings.submit,
                isLoading: submitting,
                onPressed: submitted ? () {} : controller.submit,
              ),
            ),
          ],
        );
      }),
    );
  }
}
