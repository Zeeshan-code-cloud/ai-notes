import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../core/routes/app_routes.dart';
import '../utils/app_colors.dart';
import 'custom_button.dart';
import 'custom_text.dart';

class SubscriptionDialog extends StatelessWidget {
  final String? title;
  final String? message;
  const SubscriptionDialog({super.key, this.title, this.message});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Color(0xFFF3E8FF),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.workspace_premium_rounded,
                color: Color(0xFF7B61FF),
                size: 40,
              ),
            ),
            const SizedBox(height: 20),
            CustomText(
              title ?? 'Usage Limit Reached',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 12),
            CustomText(
              message ??
                  'Free users can only use AI features twice. Subscribe now to unlock unlimited access and all premium features!',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: Color(0xFF4B5563),
              ),
            ),
            const SizedBox(height: 24),
            CustomButton(
              label: 'Subscribe Now',
              onPressed: () {
                Get.back(); // Close dialog
                Get.toNamed(AppRoutes.subscription);
              },
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => Get.back(),
              child: const CustomText(
                'Maybe Later',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF6B7280),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static void show({String? title, String? message}) {
    Get.dialog(
      SubscriptionDialog(
        title: title,
        message: message,
      ),
      barrierDismissible: true,
    );
  }
}
