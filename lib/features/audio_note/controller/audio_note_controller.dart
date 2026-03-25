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

  // ---------------- Timer ----------------
  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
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

  // ---------------- Mic Permission ----------------
  Future<bool> requestMicPermission() async {
    var status = await Permission.microphone.status;
    print("Initial mic status: $status");

    if (!status.isGranted) {
      status = await Permission.microphone.request();
      print("After request mic status: $status");
    }

    if (status.isDenied || status.isPermanentlyDenied) {
      print("❌ Mic permission denied");

      // iOS me permanently denied ho to settings open karo
      if (status.isPermanentlyDenied) {
        openAppSettings();
      }

      Get.snackbar(
        'Microphone Permission',
        'Please allow microphone access from settings',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }

    return status.isGranted;
  }

  // ---------------- Recording ----------------
  Future<void> startRecording() async {
    print("🎙️ startRecording() called");
    //
    // final hasPermission = await requestMicPermission();
    // if (!hasPermission) return;

    if (state.value == AudioNoteState.recording) {
      print("⚠️ Already recording");
      return;
    }

    try {
      seconds.value = 0;
      state.value = AudioNoteState.recording;
      _startTimer();

      await _transcriptionService.startListening(
        onResult: (text) {
          print("📝 Partial transcription: $text");
        },
        onError: (error) {
          print("❌ Transcription error: $error");
          stopRecording();
        },
      );

      print("✅ Recording started");
    } catch (e) {
      print("❌ Error starting recording: $e");
      state.value = AudioNoteState.idle;
      _stopTimer();
    }
  }

  Future<String?> stopRecording() async {
    print("🛑 stopRecording() called");

    if (state.value != AudioNoteState.recording) return null;

    try {
      final text = await _transcriptionService.stopListening();
      _stopTimer();
      state.value = AudioNoteState.idle;
      print("✅ Recording stopped. Result: $text");
      return text;
    } catch (e) {
      print("❌ Error stopping recording: $e");
      _stopTimer();
      state.value = AudioNoteState.idle;
      return null;
    }
  }

  Future<void> toggleRecording(Function(String) onFinished) async {
    if (state.value == AudioNoteState.recording) {
      final text = await stopRecording();
      if (text != null && text.trim().isNotEmpty) {
        onFinished(text);
      }
    } else {
      await startRecording();
    }
  }

  String get formattedTime {
    final minutes = seconds.value ~/ 60;
    final secs = seconds.value % 60;
    return '${minutes.toString().padLeft(2, '0')} : ${secs.toString().padLeft(2, '0')}';
  }

  @override
  void onClose() {
    _stopTimer();
    super.onClose();
  }
}