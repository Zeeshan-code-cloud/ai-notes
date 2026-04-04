import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../utils/export.dart';
import 'custom_text.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final Widget? trailing;
  final String title;
  final VoidCallback? onBack;

  const CustomAppBar({
    super.key,
    this.trailing,
    required this.title,
    this.onBack,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Container(
        height: preferredSize.height,
        alignment: Alignment.center,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            GestureDetector(
              onTap: onBack ?? Get.back,
              child: Container(
                width: 32,
                height: 32,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.arrow_back,
                  size: 16,
                  color: Colors.black,
                ),
              ),
            ),
            Expanded(
              child: Center(
                child: CustomText(
                  title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.black,
                  ),
                ),
              ),
            ),
            trailing ?? const SizedBox(
              width: 24,
              height: 24,
            ),
          ],
        ),
      ),
    );
  }
}

