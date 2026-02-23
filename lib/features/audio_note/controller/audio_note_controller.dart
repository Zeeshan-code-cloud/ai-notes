import 'dart:async';

import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../core/base/base_controller.dart';
import '../../../core/services/export.dart';

enum AudioNoteState { idle, recording, playing }

class AudioNoteController extends BaseController {
  final Rx<AudioNoteState> state = AudioNoteState.idle.obs;
  final RxInt seconds = 0.obs;

  Timer? _timer;
  final AudioTranscriptionService _transcriptionService =
      AudioTranscriptionServiceImpl();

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

  void onDeletePressed() {
    _stopTimer();
    seconds.value = 0;
    state.value = AudioNoteState.idle;
  }
  Future<bool> requestMicPermission() async {
    var status = await Permission.microphone.status;

    if (status.isGranted) return true;

    status = await Permission.microphone.request();

    return status.isGranted;
  }
  Future<String?> recordAndTranscribe() async {
    print("🎙️ recordAndTranscribe() called");
    print("👉 Current state: ${state.value}");
    requestMicPermission();
    if (state.value == AudioNoteState.recording) {
      print("⚠️ Already recording. Ignoring call.");
      return null;
    }

    try {
      seconds.value = 0;
      state.value = AudioNoteState.recording;

      print("🟢 State changed to RECORDING");
      print("⏱️ Timer starting...");

      _startTimer();

      print("🎤 Calling transcription service...");
      final stopwatch = Stopwatch()..start();

      final String? text =
      await _transcriptionService.transcribeFromMic();

      stopwatch.stop();

      print("✅ Transcription finished");
      print("⏳ Duration: ${stopwatch.elapsedMilliseconds} ms");

      if (text == null) {
        print("⚠️ Transcription returned NULL");
      } else {
        print("📝 Transcription result: $text");
      }

      return text;
    } catch (e, stackTrace) {
      print("❌ Error during transcription:");
      print(e);
      print(stackTrace);
      return null;
    } finally {
      print("🛑 Stopping timer...");
      _stopTimer();

      state.value = AudioNoteState.idle;
      print("🔵 State changed to IDLE");
    }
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
