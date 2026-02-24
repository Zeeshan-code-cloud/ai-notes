import 'dart:async';

import 'package:speech_to_text/speech_to_text.dart' as stt;

import 'audio_transcription_service.dart';

class AudioTranscriptionServiceImpl implements AudioTranscriptionService {
  final stt.SpeechToText _speechToText = stt.SpeechToText();
  bool _initialized = false;

  @override
  Future<void> init() async {
    print("🎙️ SpeechToText init() called");
    if (_initialized) {
      print("✅ SpeechToText already initialized");
      return;
    }
    try {
      final bool available = await _speechToText.initialize(
        onError: (errorNotification) {
          print("❌ SpeechToText errorNotification: $errorNotification");
          _initialized = false;
        },
        onStatus: (status) {
          print("🎙️ SpeechToText status: $status");
        },
      );
      _initialized = available;
      print("🎙️ SpeechToText available: $available");
    } catch (e) {
      print("❌ Error during SpeechToText init: $e");
      _initialized = false;
    }
  }

  @override
  Future<bool> isAvailable() async {
    if (!_initialized) {
      await init();
    }
    return _initialized;
  }

  @override
  bool get isListening => _speechToText.isListening;

  String _lastRecognizedWords = '';

  @override
  Future<void> startListening({
    required Function(String) onResult,
    required Function(dynamic) onError,
    String? localeId,
  }) async {
    final bool available = await isAvailable();
    if (!available) {
      onError('Speech to text not available');
      return;
    }

    _lastRecognizedWords = '';
    await _speechToText.listen(
      onResult: (result) {
        _lastRecognizedWords = result.recognizedWords;
        onResult(_lastRecognizedWords);
      },
      listenFor: const Duration(minutes: 5), // User manually stops
      pauseFor: const Duration(seconds: 10), // Give more time for pauses
      localeId: localeId,
    );
  }

  @override
  Future<String?> stopListening() async {
    if (_speechToText.isListening) {
      await _speechToText.stop();
    }
    return _lastRecognizedWords.isEmpty ? null : _lastRecognizedWords;
  }
}
