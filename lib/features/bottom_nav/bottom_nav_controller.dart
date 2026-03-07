import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/export.dart';
import '../../../domain/export.dart';
import '../ai_chat/view/ai_chat_view.dart';
import '../history/controller/history_controller.dart';
import '../history/view/history_view.dart';
import '../home/view/home_view.dart';
import '../settings/view/settings_view.dart';

class BottomNavController extends BaseController {
  final RxInt index = 0.obs;

  final List<Widget> tabs = <Widget>[
    const HomeView(),
    const HistoryView(),
    const AiChatView(),
    const SettingsView(),
  ];

  RxBool isLoading = false.obs;
  final userManagementUseCase = Get.find<UserManagementUseCase>();

  @override
  void onInit() {
    super.onInit();
    //getUser();
  }

  void setIndex(int value) {
    index.value = value;
    if (value == 1) {
      // If History tab is selected, refresh the history list
      if (Get.isRegistered<HistoryController>()) {
        Get.find<HistoryController>().refreshHistory();
      }
    }
  }

  // getUser() async {
  //   isLoading.value = true;
  //   final response = await userManagementUseCase.getUser();
  //   response.fold(
  //     (error) {
  //       AppUtils.showSnack(title: error.title, message: error.description);
  //       isLoading.value = false;
  //     },
  //     (success) {
  //       isLoading.value = false;
  //     },
  //   );
  // }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
  }
}
