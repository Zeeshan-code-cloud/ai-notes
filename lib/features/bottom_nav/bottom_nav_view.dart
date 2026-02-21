import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

import '../../utils/export.dart';
import 'bottom_nav_controller.dart';

class BottomNavView extends GetView<BottomNavController> {
  const BottomNavView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Scaffold(
        backgroundColor: AppColors.white,
        body: controller.tabs[controller.index.value],
        extendBody: true,
        bottomNavigationBar: SafeArea(
          child: Container(
            margin: const EdgeInsets.fromLTRB(08, 0, 08, 12),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 08),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.20),
              borderRadius: BorderRadius.circular(100),
              border: Border.all(color: AppColors.white, width: 2),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildNavItem(icon: AppAssets.navHome, index: 0),
                _buildNavItem(icon: AppAssets.navHistory, index: 1),
                _buildNavItem(icon: AppAssets.navAiChat, index: 2),
                _buildNavItem(icon: AppAssets.navSettings, index: 3),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({required String icon, required int index}) {
    final isSelected = controller.index.value == index;

    return GestureDetector(
      onTap: () => controller.setIndex(index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.black : AppColors.white,
          borderRadius: BorderRadius.circular(100),
          gradient: isSelected
              ? const LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: <Color>[Color(0xFF6366F1), Color(0xFFEC4899)],
                )
              : null,
        ),
        child: SvgPicture.asset(
          icon,
          height: 24,
          width: 24,
          colorFilter: ColorFilter.mode(
            isSelected
                ? AppColors.white
                : AppColors.primary.withValues(alpha: 0.53),
            BlendMode.srcIn,
          ),
        ),
      ),
    );
  }
}
