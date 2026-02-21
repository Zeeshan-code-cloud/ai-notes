import 'package:get/get.dart';

import '../controller/youtube_notes_controller.dart';

class YoutubeNotesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<YoutubeNotesController>(() => YoutubeNotesController());
  }
}

