import 'package:ai_meeting_notes/features/ai_chat/controller/ai_chat_controller.dart';
import 'package:ai_meeting_notes/features/history/controller/history_controller.dart';
import 'package:ai_meeting_notes/features/home/controller/home_controller.dart';
import 'package:get/get.dart';
import '../settings/export.dart';
import 'bottom_nav_controller.dart';

class BottomNavBindings extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<BottomNavController>(() => BottomNavController());
    Get.lazyPut<HomeController>(() => HomeController());
    Get.lazyPut<AiChatController>(() => AiChatController());
    Get.lazyPut<SettingsController>(() => SettingsController());
    Get.lazyPut<HistoryController>(() => HistoryController());
  }
}
