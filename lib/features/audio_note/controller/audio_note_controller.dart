import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:smart_permission/smart_permission.dart';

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
  Future<bool> requestMicPermission(BuildContext context) async {
     final micGranted = await SmartPermission.request(
      context,
      permission: Permission.microphone,
      title: "Microphone Permission",
      description: "We need microphone access to record audio notes.",
    );

     bool speechGranted = true;
    if (GetPlatform.isIOS) {
      speechGranted = await SmartPermission.request(
        context,
        permission: Permission.speech,
        title: "Speech Recognition",
        description: "We need speech access to convert voice into text.",
      );
    }


    print("Mic granted: $micGranted");
    print("Speech granted: $speechGranted");

    return micGranted && speechGranted;
  }


  Future<void> startRecording(BuildContext context) async {
    print("🎙️ startRecording() called");

    if (await _usageService.isLimitReached()) {
      Get.toNamed(AppRoutes.subscription);
      return;
    }
    
    final hasPermission = await requestMicPermission(context);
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

  Future<void> toggleRecording(BuildContext context,Function(String) onFinished) async {
    if (state.value == AudioNoteState.recording) {
      final text = await stopRecording();
      if (text != null && text.trim().isNotEmpty) {
        onFinished(text);
      }
    } else {
      await startRecording(context);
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
