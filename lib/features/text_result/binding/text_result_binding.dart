import 'package:get/get.dart';

import '../controller/text_result_controller.dart';

class TextResultBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<TextResultController>(() => TextResultController());
  }
}

