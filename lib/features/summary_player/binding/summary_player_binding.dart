import 'package:get/get.dart';
import '../controller/summary_player_controller.dart';

class SummaryPlayerBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SummaryPlayerController>(() => SummaryPlayerController());
  }
}
