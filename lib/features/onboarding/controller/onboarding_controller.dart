import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/services/storage_services/export.dart';

class OnboardingController extends GetxController {
  final PageController pageController = PageController();
  final RxInt currentPage = 0.obs;

  void onPageChanged(int index) {
    currentPage.value = index;
  }

  void next() {
    if (currentPage.value < 1) {
      pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    } else {
      completeOnboarding();
    }
  }

  void skip() {
    completeOnboarding();
  }

  void completeOnboarding() {
    final storageRepo = Get.find<StorageRepo>();
    storageRepo.setBool(StorageKeys.hasSeenOnboarding, true);
    Get.offAllNamed(AppRoutes.bottomNav);
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }
}
