import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/services/usage_service.dart';
import '../../../utils/export.dart';
import '../../../widgets/export.dart';
import '../../../widgets/subscription_dialog.dart';
import '../controller/home_controller.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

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
            colors: <Color>[Color(0xFFE6DFFF), Color(0xFFF7D9F5)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: AppUtils.screenPadding(context).copyWith(top: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(controller),
                const SizedBox(height: 20),
                _PremiumCard(),
                const SizedBox(height: 24),
                const CustomText(
                  'Quick Access',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 16),
                _QuickAccessGrid(),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(HomeController controller) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        CustomText(
          controller.getGreeting(),
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.black,
          ),
        ),
        GestureDetector(
          onTap: () => Get.toNamed(AppRoutes.subscription),
          child: Container(
            width: 36,
            height: 36,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.white),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Center(
              child: SvgPicture.asset(
                AppAssets.homePremiumIcon,
                width: 18,
                height: 18,
              ),
            ),
          ),
        ),
      ],
    );
  }}

class _PremiumCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Get.toNamed(AppRoutes.subscription),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: <Color>[Color(0xFF7B61FF), Color(0xFFF973D1)],
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(left: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    CustomText(
                      'Premium Plan',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 6),
                    CustomText(
                      'Unlock your Meetings & get all\npremium Features',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 12),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Image.asset(
              AppAssets.homePremiumBanner,
              width: 150,
              height: 150,
              fit: BoxFit.contain,
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickAccessGrid extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: const [
        _QuickAccessRow(
          first: _QuickAccessItemData(
            title: 'Audio',
            subtitle: 'Record your Audio',
            backgroundColor: Color(0xFF8973FF),
            iconPath: AppAssets.homeQuickAudio,
          ),
          second: _QuickAccessItemData(
            title: 'Upload Files',
            subtitle: 'Upload Any Files',
            backgroundColor: Color(0xFFFFBE75),
            iconPath: AppAssets.homeQuickUploadFiles,
          ),
        ),
        SizedBox(height: 16),
        _QuickAccessRow(
          first: _QuickAccessItemData(
            title: 'YouTube Note',
            subtitle: 'Paste YouTube Link',
            backgroundColor: Color(0xFFDD6FD8),
            iconPath: AppAssets.homeQuickYoutubeNotes,
          ),
          second: _QuickAccessItemData(
            title: 'Text',
            subtitle: 'Paste your Text',
            backgroundColor: Color(0xFF426FFD),
            iconPath: AppAssets.homeQuickText,
          ),
        ),
      ],
    );
  }
}

class _QuickAccessRow extends StatelessWidget {
  final _QuickAccessItemData first;
  final _QuickAccessItemData second;

  const _QuickAccessRow({required this.first, required this.second});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: _QuickAccessCard(data: first)),
        const SizedBox(width: 16),
        Expanded(child: _QuickAccessCard(data: second)),
      ],
    );
  }
}

class _QuickAccessItemData {
  final String title;
  final String subtitle;
  final Color backgroundColor;
  final String iconPath;

  const _QuickAccessItemData({
    required this.title,
    required this.subtitle,
    required this.backgroundColor,
    required this.iconPath,
  });
}

class _QuickAccessCard extends StatelessWidget {
  final _QuickAccessItemData data;

  const _QuickAccessCard({required this.data});

  @override
  Widget build(BuildContext context) {
    final UsageService usageService = UsageService();
    final bool isAudioCard = data.title == 'Audio';
    final bool isUploadCard = data.title == 'Upload Files';
    final bool isYoutubeCard = data.title == 'YouTube Note';
    final bool isTextCard = data.title == 'Text';

    void onTap() async {
      if (await usageService.isLimitReached()) {
        SubscriptionDialog.show();
        return;
      }

      if (isAudioCard) {
        Get.toNamed(AppRoutes.audioNote);
      } else if (isUploadCard) {
        Get.toNamed(AppRoutes.uploadFile);
      } else if (isYoutubeCard) {
        Get.toNamed(AppRoutes.youtubeNotes);
      } else if (isTextCard) {
        Get.toNamed(AppRoutes.pasteText);
      }
      
      // Increment usage after navigating to an AI feature
      await  usageService.incrementUsageCount();
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: data.backgroundColor.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: data.backgroundColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: data.backgroundColor,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: SvgPicture.asset(data.iconPath, width: 20, height: 20),
              ),
            ),
            const SizedBox(height: 12),
            CustomText(
              data.title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 4),
            CustomText(
              data.subtitle,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: Color(0xFF4B5563),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
