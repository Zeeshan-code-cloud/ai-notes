import 'dart:async';

import 'package:ai_meeting_notes/core/base/export.dart';
import 'package:get/get.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/services/storage_services/export.dart';

class SplashController extends BaseController {
  @override
  void onReady() {
    super.onReady();
    Future.delayed(const Duration(seconds: 2), () {
      final storageRepo = Get.find<StorageRepo>();
      final bool hasSeenOnboarding = storageRepo.getBool(StorageKeys.hasSeenOnboarding) ?? false;
      
      if (hasSeenOnboarding) {
        Get.offNamed(AppRoutes.bottomNav);
      } else {
        Get.offNamed(AppRoutes.onboarding);
      }
    });
  }
}
