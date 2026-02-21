import 'package:get/get.dart';

import '../../../core/base/base_controller.dart';

class YoutubeNotesController extends BaseController {
  final RxString youtubeUrl = ''.obs;

  void onUrlChanged(String value) {
    youtubeUrl.value = value;
  }
}
