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
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[Color(0xFFBEA5FF), Color(0xFFF5A8E8)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: AppUtils.screenPadding(context),
            child: Column(
              children: [
                _buildTopBar(),
                const SizedBox(height: 16),
                Expanded(
                  child: PageView(
                    controller: controller.pageController,
                    onPageChanged: controller.onPageChanged,
                    children: const [
                      _OnboardingPage(
                        imagePath: AppAssets.onboarding1,
                        title: 'Smart & Organized Notes',
                        description:
                            'All your meetings saved, searchable,\nand neatly organized.',
                        primaryButtonLabel: 'Next',
                      ),
                      _OnboardingPage(
                        imagePath: AppAssets.onboarding2,
                        title: 'Capture Every Meeting',
                        description:
                            'Record meetings and never miss\nimportant discussions again.',
                        primaryButtonLabel: 'Get Started',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                _buildPageIndicator(),
                const SizedBox(height: 24),
                _buildActionButton(),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Align(
      alignment: Alignment.centerRight,
      child: GestureDetector(
        onTap: controller.skip,
        child: const CustomText(
          'Skip',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _buildPageIndicator() {
    return Obx(() {
      final int index = controller.currentPage.value;
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List<Widget>.generate(3, (int i) {
          final bool isActive = i == index + 1;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: isActive ? 10 : 8,
            height: isActive ? 10 : 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isActive
                  ? Colors.white
                  : Colors.white.withValues(alpha: 0.5),
            ),
          );
        }),
      );
    });
  }

  Widget _buildActionButton() {
    return Obx(() {
      final bool isLast = controller.currentPage.value == 1;
      return CustomButton(
        label: isLast ? 'Get Started' : 'Next',
        onPressed: controller.next,
      );
    });
  }
}

class _OnboardingPage extends StatelessWidget {
  final String imagePath;
  final String title;
  final String description;
  final String primaryButtonLabel;

  const _OnboardingPage({
    required this.imagePath,
    required this.title,
    required this.description,
    required this.primaryButtonLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(flex: 3, child: Center(child: Image.asset(imagePath))),
        const SizedBox(height: 16),
        Expanded(
          flex: 2,
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.96),
              borderRadius: BorderRadius.circular(32),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                CustomText(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 12),
                CustomText(
                  description,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
