import 'package:get/get.dart';

import '../controller/paste_text_controller.dart';

class PasteTextBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PasteTextController>(() => PasteTextController());
  }
}

