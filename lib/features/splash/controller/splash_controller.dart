import 'dart:async';

import 'package:ai_meeting_notes/core/base/export.dart';
import 'package:get/get.dart';

import '../../../core/routes/app_routes.dart';

class SplashController extends BaseController {
  @override
  void onReady() {
    super.onReady();
    Future.delayed(const Duration(seconds: 2), () {
      Get.offNamed(AppRoutes.onboarding);
    });
  }
}
