import 'package:ai_meeting_notes/utils/export.dart';
import 'package:ai_meeting_notes/widgets/export.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controller/onboarding_controller.dart';
import '../models/onboarding_model.dart';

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
          child: Column(
            children: [
              _buildTopBar(context),
              const SizedBox(height: 16),
              Expanded(
                flex: 1,
                child: PageView(
                  controller: controller.pageController,
                  onPageChanged: controller.onPageChanged,
                  children: const [
                    _OnboardingPage(imagePath: AppAssets.onboarding1),
                    _OnboardingPage(imagePath: AppAssets.onboarding2),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Expanded(
                flex: 1,
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(32),
                      topRight: Radius.circular(32),
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SizedBox(height: 16),
                      _GradientTitleText(
                        text:
                            onBoardingList[controller.currentPage.value].title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: 'Lufga',
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      CustomText(
                        onBoardingList[controller.currentPage.value]
                            .description,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                      _buildPageIndicator(),
                      const SizedBox(height: 24),
                      _buildActionButton(),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: MediaQuery.of(context).size.height * 0.015,
      ),
      child: Align(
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
      ),
    );
  }

  Widget _buildPageIndicator() {
    return Obx(() {
      final int index = controller.currentPage.value;
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List<Widget>.generate(2, (int i) {
          final bool isActive = i == index;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: isActive ? 10 : 8,
            height: isActive ? 10 : 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isActive
                  ? AppColors.primary
                  : AppColors.primary.withValues(alpha: 0.5),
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

  const _OnboardingPage({required this.imagePath});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Center(child: Image.asset(imagePath)),
    );
  }
}

class _GradientTitleText extends StatelessWidget {
  final String text;
  final TextStyle style;
  final TextAlign textAlign;

  const _GradientTitleText({
    required this.text,
    required this.style,
    this.textAlign = TextAlign.start,
  });

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      shaderCallback: (Rect bounds) {
        return const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: <Color>[Color(0xFF6366F1), Color(0xFFEC4899)],
        ).createShader(Offset.zero & bounds.size);
      },
      blendMode: BlendMode.srcIn,
      child: Text(text, textAlign: textAlign, style: style),
    );
  }
}
