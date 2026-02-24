import 'dart:async';

abstract class AudioTranscriptionService {
  Future<void> init();

  Future<bool> isAvailable();

  Future<void> startListening({
    required Function(String) onResult,
    required Function(dynamic) onError,
    String? localeId,
  });

  Future<String?> stopListening();

  bool get isListening;
}
