import 'dart:async';

import 'package:get/get.dart';

import '../../../core/base/base_controller.dart';

enum AudioNoteState {
  idle,
  recording,
  playing,
}

class AudioNoteController extends BaseController {
  final Rx<AudioNoteState> state = AudioNoteState.idle.obs;
  final RxInt seconds = 0.obs;

  Timer? _timer;

  bool get hasRecording => seconds.value > 0;

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      seconds.value++;
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  void onRecordPressed() {
    if (state.value == AudioNoteState.recording) {
      _stopTimer();
      state.value = AudioNoteState.playing;
      return;
    }

    seconds.value = 0;
    state.value = AudioNoteState.recording;
    _startTimer();
  }

  void onPlayPausePressed() {
    if (!hasRecording) {
      return;
    }

    if (state.value == AudioNoteState.playing) {
      state.value = AudioNoteState.idle;
      return;
    }

    state.value = AudioNoteState.playing;
  }

  void onDeletePressed() {
    _stopTimer();
    seconds.value = 0;
    state.value = AudioNoteState.idle;
  }

  String get formattedTime {
    final int minutes = seconds.value ~/ 60;
    final int secs = seconds.value % 60;
    final String m = minutes.toString().padLeft(2, '0');
    final String s = secs.toString().padLeft(2, '0');
    return '$m : $s';
  }

  @override
  void onClose() {
    _stopTimer();
    super.onClose();
  }
}

