// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/routes/app_routes.dart';
import '../controllers/home_controller.dart';

/// Screen responsible for displaying the list of available Questionnaires.
///
/// Shows a green "Submitted ✓" badge on tiles where the user has already
/// submitted a response, and passes view-only arguments for those items.
class HomeScreen extends GetView<HomeController> {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.homeTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () => Get.toNamed(Routes.profile),
          ),
        ],
      ),
      body: Obx(() {
        // Loading state — single outer Obx covers both isLoading and questionnaires
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        // Empty state
        if (controller.questionnaires.isEmpty) {
          return const Center(child: Text(AppStrings.noQuestionnaires));
        }

        return ListView.builder(
          itemCount: controller.questionnaires.length,
          itemBuilder: (context, index) {
            final questionnaire = controller.questionnaires[index];

            // isSubmitted is read INSIDE the outer Obx so the reactive
            // submittedIds set is properly tracked for updates.
            final bool isSubmitted = controller.submittedIds.contains(
              questionnaire.id,
            );

            return ListTile(
              leading: CircleAvatar(
                backgroundColor: isSubmitted
                    ? AppColors.success
                    : Theme.of(context).colorScheme.primary,
                child: Text(
                  '${index + 1}',
                  style: const TextStyle(color: Colors.white),
                ),
              ),
              title: Text(
                questionnaire.title,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    questionnaire.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  // Green submitted badge
                  if (isSubmitted)
                    Padding(
                      padding: const EdgeInsets.only(top: 4.0),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.success.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.success,
                            width: 0.8,
                          ),
                        ),
                        child: const Text(
                          AppStrings.submittedBadge,
                          style: TextStyle(
                            color: AppColors.success,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              trailing: Icon(
                isSubmitted ? Icons.check_circle : Icons.chevron_right,
                color: isSubmitted ? AppColors.success : null,
              ),
              onTap: () {
                Get.toNamed(
                  Routes.questionnaire,
                  arguments: {
                    'questionnaire': questionnaire,
                    'isAlreadySubmitted': isSubmitted,
                  },
                );
              },
            );
          },
        );
      }),
    );
  }
}
