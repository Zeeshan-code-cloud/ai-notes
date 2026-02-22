import 'dart:async';

abstract class AudioTranscriptionService {
  Future<void> init();

  Future<bool> isAvailable();

  Future<String?> transcribeFromMic({
    Duration listenFor = const Duration(seconds: 60),
    Duration pauseFor = const Duration(seconds: 3),
    String? localeId,
  });
}
