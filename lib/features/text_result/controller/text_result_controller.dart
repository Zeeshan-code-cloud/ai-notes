import 'package:get/get.dart';

import '../../../core/base/base_controller.dart';

class TextResultController extends BaseController {
  final RxString text = ''.obs;

  void setText(String value) {
    text.value = value;
  }
}

