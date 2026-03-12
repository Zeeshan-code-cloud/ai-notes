import 'dart:async';

import 'package:flutter/material.dart';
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

    PermissionStatus micStatus = await Permission.microphone.status;
    PermissionStatus speechStatus =
    GetPlatform.isIOS ? await Permission.speech.status : PermissionStatus.granted;

    // Already granted
    if (micStatus.isGranted && speechStatus.isGranted) {
      return true;
    }

    // Request permissions
    final results = await [
      Permission.microphone,
      if (GetPlatform.isIOS) Permission.speech,
    ].request();

    micStatus = results[Permission.microphone] ?? micStatus;
    speechStatus =
    GetPlatform.isIOS ? (results[Permission.speech] ?? speechStatus) : PermissionStatus.granted;

    if (micStatus.isGranted && speechStatus.isGranted) {
      return true;
    }

    // Permanently denied → open settings
    if (micStatus.isPermanentlyDenied ||
        (GetPlatform.isIOS && speechStatus.isPermanentlyDenied)) {

      Get.dialog(
        AlertDialog(
          title: const Text("Permission Required"),
          content: const Text(
              "Microphone and Speech permissions are required. Please enable them from app settings."),
          actions: [
            TextButton(
              onPressed: () => Get.back(),
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () {
                openAppSettings();
                Get.back();
              },
              child: const Text("Open Settings"),
            ),
          ],
        ),
      );

      return false;
    }

    // Normal deny
    return false;
  }
  Future<bool> _showRetryDialog({required bool isPermanentlyDenied}) async {
    final result = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Permission Required'),
        content: Text(isPermanentlyDenied
            ? 'Microphone${GetPlatform.isIOS ? " and Speech" : ""} permissions are required. Please ensure they are enabled in your device settings.'
            : 'Microphone permission is needed to record and transcribe your voice.'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          if (isPermanentlyDenied)
            TextButton(
              onPressed: () {
                openAppSettings();
                Get.back(result: false);
              },
              child: const Text('Open Settings'),
            )
          else
            TextButton(
              onPressed: () => Get.back(result: true),
              child: const Text('Grant Permission'),
            ),
        ],
      ),
    );

    if (result == true) {
      // Re-request (this will only happen if NOT permanently denied)
      return await requestMicPermission();
    }
    return false;
  }

  Future<void> startRecording() async {
    print("🎙️ startRecording() called");
    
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
