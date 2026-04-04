import 'package:flutter_tts/flutter_tts.dart';

abstract class TtsService {
  Future<void> speak(String text);
  Future<void> stop();
  Future<void> pause();
  void setProgressHandler(Function(String text, int start, int end, String word) handler);
  void setCompletionHandler(VoidCallback handler);
}

class TtsServiceImpl implements TtsService {
  final FlutterTts _flutterTts = FlutterTts();

  TtsServiceImpl() {
    _initTts();
  }

  Future<void> _initTts() async {
    await _flutterTts.setLanguage("en-US");
    await _flutterTts.setSpeechRate(0.5);
    await _flutterTts.setVolume(1.0);
    await _flutterTts.setPitch(1.0);
    
    // Fix iOS silent switch overriding playback
    await _flutterTts.setSharedInstance(true);
    await _flutterTts.setIosAudioCategory(
      IosTextToSpeechAudioCategory.playback,
      [
        IosTextToSpeechAudioCategoryOptions.allowBluetooth,
        IosTextToSpeechAudioCategoryOptions.allowBluetoothA2DP,
        IosTextToSpeechAudioCategoryOptions.mixWithOthers,
        IosTextToSpeechAudioCategoryOptions.defaultToSpeaker
      ],
      IosTextToSpeechAudioMode.defaultMode,
    );
  }

  @override
  Future<void> speak(String text) async {
    if (text.isNotEmpty) {
      await _flutterTts.speak(text);
    }
  }

  @override
  Future<void> stop() async {
    await _flutterTts.stop();
  }

  @override
  Future<void> pause() async {
    await _flutterTts.pause();
  }

  @override
  void setProgressHandler(Function(String text, int start, int end, String word) handler) {
    _flutterTts.setProgressHandler(handler);
  }

  @override
  void setCompletionHandler(Function() handler) {
    _flutterTts.setCompletionHandler(handler);
  }
}

typedef VoidCallback = void Function();
