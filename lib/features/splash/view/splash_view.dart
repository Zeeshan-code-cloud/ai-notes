import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ai_meeting_notes/utils/export.dart';
import 'package:ai_meeting_notes/widgets/export.dart';

import '../controller/splash_controller.dart';

class SplashView extends GetView<SplashController> {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Padding(
        padding: AppUtils.screenPadding(context),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              CustomText(
                'Ai Meeting Notes',
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 12),
              CustomText(
                'Smart summaries for every meeting',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
