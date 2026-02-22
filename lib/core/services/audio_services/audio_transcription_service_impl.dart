import 'dart:async';

import 'package:speech_to_text/speech_to_text.dart' as stt;

import 'audio_transcription_service.dart';

class AudioTranscriptionServiceImpl implements AudioTranscriptionService {
  final stt.SpeechToText _speechToText = stt.SpeechToText();
  bool _initialized = false;

  @override
  Future<void> init() async {
    if (_initialized) {
      return;
    }
    final bool available = await _speechToText.initialize();
    _initialized = available;
  }

  @override
  Future<bool> isAvailable() async {
    if (!_initialized) {
      await init();
    }
    return _initialized;
  }

  @override
  Future<String?> transcribeFromMic({
    Duration listenFor = const Duration(seconds: 60),
    Duration pauseFor = const Duration(seconds: 3),
    String? localeId,
  }) async {
    final bool available = await isAvailable();
    if (!available) {
      return null;
    }

    final Completer<String?> completer = Completer<String?>();
    String lastRecognizedWords = '';

    await _speechToText.listen(
      onResult: (result) {
        lastRecognizedWords = result.recognizedWords;
        if (result.finalResult && !completer.isCompleted) {
          completer.complete(
            lastRecognizedWords.isEmpty ? null : lastRecognizedWords,
          );
        }
      },
      listenFor: listenFor,
      pauseFor: pauseFor,
      localeId: localeId,
    );

    completer.future.then((_) async {
      if (_speechToText.isListening) {
        await _speechToText.stop();
      }
    });

    return completer.future.timeout(
      listenFor + const Duration(seconds: 2),
      onTimeout: () async {
        if (_speechToText.isListening) {
          await _speechToText.stop();
        }
        if (lastRecognizedWords.isEmpty) {
          return null;
        }
        return lastRecognizedWords;
      },
    );
  }
}
