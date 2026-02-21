import 'package:get/get.dart';

import '../controller/audio_note_controller.dart';

class AudioNoteBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AudioNoteController>(() => AudioNoteController());
  }
}

