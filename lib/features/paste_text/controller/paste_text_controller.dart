import 'package:get/get.dart';

import '../../../core/base/base_controller.dart';

class PasteTextController extends BaseController {
  final RxString text = ''.obs;

  void onTextChanged(String value) {
    text.value = value;
  }

  int get length => text.value.length;

  bool get canSummarize => text.value.trim().isNotEmpty;
}

