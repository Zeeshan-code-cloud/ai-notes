import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../core/base/base_controller.dart';
import '../../../core/services/export.dart';
import '../../../core/services/usage_service.dart';
import '../../../core/routes/app_routes.dart';

enum AudioNoteState { idle, recording, playing }

class AudioNoteController extends BaseController {
  final Rx<AudioNoteState> state = AudioNoteState.idle.obs;
  final RxInt seconds = 0.obs;

  Timer? _timer;
  final AudioTranscriptionService _transcriptionService =
      AudioTranscriptionServiceImpl();
  final UsageService _usageService = UsageService();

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
    final mic = await Permission.microphone.request();
    final speech = GetPlatform.isIOS
        ? await Permission.speech.request()
        : PermissionStatus.granted;

    print("Mic permission: $mic");
    print("Speech permission: $speech");

    return mic.isGranted && speech.isGranted;
  }



  Future<void> startRecording() async {
    print("🎙️ startRecording() called");

    if (await _usageService.isLimitReached()) {
      Get.toNamed(AppRoutes.subscription);
      return;
    }
    
    final hasPermission = await requestMicPermission();
    if (!hasPermission) {
      print("❌ Mic or Speech permission denied");
      return;
    }

    if (state.value == AudioNoteState.recording) {
      print("⚠️ Already recording. Ignoring call.");
      return;
    }

    try {
      seconds.value = 0;
      state.value = AudioNoteState.recording;
      _startTimer();

      print("🎤 Starting transcription service...");
      await _transcriptionService.startListening(
        onResult: (text) {
          // You could update UI with partial text here if needed
          print("📝 Partial transcription: $text");
        },
        onError: (error) {
          print("❌ Transcription error: $error");
          stopRecording();
        },
      );
    } catch (e, stackTrace) {
      print("❌ Error starting recording: $e");
      print(stackTrace);
      state.value = AudioNoteState.idle;
      _stopTimer();
    }
  }

  Future<String?> stopRecording() async {
    print("🛑 stopRecording() called");
    if (state.value != AudioNoteState.recording) {
      return null;
    }

    try {
      final text = await _transcriptionService.stopListening();
      _stopTimer();
      state.value = AudioNoteState.idle;

      if (text != null && text.trim().isNotEmpty) {
        await _usageService.incrementUsageCount();
      }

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
