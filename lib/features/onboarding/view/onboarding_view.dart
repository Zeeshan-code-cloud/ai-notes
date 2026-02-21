import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ai_meeting_notes/utils/export.dart';
import 'package:ai_meeting_notes/widgets/export.dart';

import '../controller/onboarding_controller.dart';

class OnboardingView extends GetView<OnboardingController> {
  const OnboardingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Padding(
        padding: AppUtils.screenPadding(context),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const CustomText(
              'Welcome to Ai Meeting Notes',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            const CustomText(
              'Capture, summarize, and revisit key decisions from every meeting.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            CustomButton(
              label: 'Get Started',
              onPressed: controller.completeOnboarding,
            ),
          ],
        ),
      ),
    );
  }
}
