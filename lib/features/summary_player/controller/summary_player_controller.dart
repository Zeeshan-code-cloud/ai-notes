import 'dart:async';
import 'package:get/get.dart';
import '../../../core/base/base_controller.dart';
import '../../../core/services/tts_service.dart';

class SummaryPlayerController extends BaseController {
  final TtsService _ttsService = TtsServiceImpl();
  final RxBool isPlaying = false.obs;
  final Rx<Duration> currentPosition = Duration.zero.obs;
  final Rx<Duration> totalDuration = const Duration(minutes: 0, seconds: 0).obs;
  
  String _textToSpeak = "";
  List<String> _textChunks = [];
  int _currentChunkIndex = 0;
  Timer? _timer;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args != null && args is String) {
      setSummaryText(args);
    }
  }

  void _chunkText(String text) {
    _textChunks = [];
    final splitWords = text.split(RegExp(r'\s+'));
    String currentChunk = '';
    
    // Chunking text by ~3000 chars to avoid flutter_tts length limits
    for (String word in splitWords) {
      if ((currentChunk.length + word.length) < 3000) {
        currentChunk += (currentChunk.isEmpty ? '' : ' ') + word;
      } else {
        _textChunks.add(currentChunk);
        currentChunk = word;
      }
    }
    if (currentChunk.isNotEmpty) {
      _textChunks.add(currentChunk);
    }
    _currentChunkIndex = 0;
  }

  void setSummaryText(String text) {
    _textToSpeak = text;
    _chunkText(text);
    
    // Estimate duration: average speaking rate is ~150 words per minute
    final wordCount = text.split(RegExp(r'\s+')).length;
    final estimatedSeconds = (wordCount / 150 * 60).toInt();
    totalDuration.value = Duration(seconds: estimatedSeconds);
    
    _ttsService.setCompletionHandler(() {
      if (!isPlaying.value) return; // Ignore if user paused manually
      
      _currentChunkIndex++;
      if (_currentChunkIndex < _textChunks.length) {
        _ttsService.speak(_textChunks[_currentChunkIndex]);
      } else {
        isPlaying.value = false;
        _stopTimer();
        currentPosition.value = totalDuration.value;
      }
    });
    
    // Auto-start
    togglePlayPause();
  }

  void togglePlayPause() {
    isPlaying.value = !isPlaying.value;
    if (isPlaying.value) {
      if (_textChunks.isNotEmpty && _currentChunkIndex < _textChunks.length) {
        _ttsService.speak(_textChunks[_currentChunkIndex]);
      }
      _startTimer();
    } else {
      _ttsService.pause();
      _stopTimer();
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (currentPosition.value < totalDuration.value) {
        currentPosition.value += const Duration(seconds: 1);
      } else {
        isPlaying.value = false;
        _stopTimer();
      }
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  void seek(double seconds) {
    currentPosition.value = Duration(seconds: seconds.toInt());
    
    if (_textChunks.isEmpty || totalDuration.value.inSeconds == 0) return;
    
    // Convert current seek time to chunk index
    double progressRatio = seconds / totalDuration.value.inSeconds.toDouble();
    int newChunkIndex = (progressRatio * _textChunks.length).floor();
    
    if (newChunkIndex >= _textChunks.length) newChunkIndex = _textChunks.length - 1;
    if (newChunkIndex < 0) newChunkIndex = 0;
    
    if (newChunkIndex != _currentChunkIndex) {
      _currentChunkIndex = newChunkIndex;
      if (isPlaying.value) {
        _ttsService.stop();
        _ttsService.speak(_textChunks[_currentChunkIndex]);
      }
    }
  }

  void skipForward() {
    final newPosition = currentPosition.value + const Duration(seconds: 10);
    if (newPosition < totalDuration.value) {
      currentPosition.value = newPosition;
    } else {
      currentPosition.value = totalDuration.value;
    }
  }

  void skipBackward() {
    final newPosition = currentPosition.value - const Duration(seconds: 10);
    if (newPosition > Duration.zero) {
      currentPosition.value = newPosition;
    } else {
      currentPosition.value = Duration.zero;
    }
  }

  String formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }

  @override
  void onClose() {
    _stopTimer();
    super.onClose();
  }
}
