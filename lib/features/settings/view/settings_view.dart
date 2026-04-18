import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../../../core/routes/app_routes.dart';
import '../../../utils/export.dart';
import '../../../widgets/export.dart';
import '../controller/settings_controller.dart';

class SettingsView extends GetView<SettingsController> {
  const SettingsView({super.key});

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
                const CustomText(
                  'Settings',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 20),
                _UpgradeCard(),
                const SizedBox(height: 24),
                const CustomText(
                  'Support',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF6B7280),
                  ),
                ),
                const SizedBox(height: 12),
                const _SupportList(),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _UpgradeCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Get.toNamed(AppRoutes.subscription),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Image.asset(
                AppAssets.settingsProIcon,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(width: 16),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  CustomText(
                    'Upgrade Plan Now!',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFDB3AA6),
                    ),
                  ),
                  SizedBox(height: 4),
                  CustomText(
                    'Enjoy all the benefits and explore more possibles',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SupportList extends StatelessWidget {
  const _SupportList();

  @override
  Widget build(BuildContext context) {
    final List<_SupportItemData> items = <_SupportItemData>[
      _SupportItemData(
        title: 'Help Center',
        iconPath: AppAssets.settingsHelpCenter,
        backgroundColor: const Color(0xFFFFF3E7),
      ),
      _SupportItemData(
        title: 'Privacy Policy',
        iconPath: AppAssets.settingsPrivacyPolicy,
        backgroundColor: const Color(0xFFEDEBFF),
      ),
      _SupportItemData(
        title: 'Terms of Services',
        iconPath: AppAssets.settingsTerms,
        backgroundColor: const Color(0xFFE5F2FF),
      ),
      _SupportItemData(
        title: 'Rate Us',
        iconPath: AppAssets.settingsRateUs,
        backgroundColor: const Color(0xFFFFF3E7),
      ),
      _SupportItemData(
        title: 'Share App',
        iconPath: AppAssets.settingsShare,
        backgroundColor: const Color(0xFFFDEBFF),
      ),
      _SupportItemData(
        title: 'More App',
        iconPath: AppAssets.settingsMoreApps,
        backgroundColor: const Color(0xFFE7F0FF),
      ),
    ];

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        children: List<Widget>.generate(items.length, (int index) {
          final _SupportItemData item = items[index];
          final bool isLast = index == items.length - 1;
          return _SupportTile(data: item, isLast: isLast);
        }),
      ),
    );
  }
}

class _SupportItemData {
  final String title;
  final String iconPath;
  final Color backgroundColor;

  _SupportItemData({
    required this.title,
    required this.iconPath,
    required this.backgroundColor,
  });
}

class _SupportTile extends StatelessWidget {
  final _SupportItemData data;
  final bool isLast;

  const _SupportTile({required this.data, required this.isLast});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SettingsController>();

    return InkWell(
      onTap: () {
        switch (data.title) {
          case 'Help Center':
            controller.openUrl('https://ai-notes-app-legal.netlify.app/contact');
            break;
          case 'Privacy Policy':
            controller.openUrl('https://ai-notes-app-legal.netlify.app/privacy-policy');
            break;
          case 'Terms of Services':
            controller.openUrl('https://ai-notes-app-legal.netlify.app/terms-and-conditions');
            break;
          case 'Rate Us':
            controller.rateUs();
            break;
          case 'Share App':
            controller.shareApp();
            break;
          case 'More App':
            controller.moreApps();
            break;
        }
      },
      child: Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 14,
          bottom: isLast ? 14 : 0,
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: data.backgroundColor,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(
                    child: SvgPicture.asset(
                      data.iconPath,
                      width: 24,
                      height: 24,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: CustomText(
                    data.title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                ),
                const Icon(Icons.chevron_right, color: Color(0xFF9CA3AF)),
              ],
            ),
            if (!isLast)
              const Padding(
                padding: EdgeInsets.only(top: 14),
                child: Divider(height: 1, color: Color(0xFFF3F4F6)),
              ),
          ],
        ),
      ),
    );
  }
}
