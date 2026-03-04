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
  Timer? _timer;

  void setSummaryText(String text) {
    _textToSpeak = text;
    // Estimate duration: average speaking rate is ~150 words per minute
    final wordCount = text.split(' ').length;
    final estimatedSeconds = (wordCount / 150 * 60).toInt();
    totalDuration.value = Duration(seconds: estimatedSeconds);
    
    _ttsService.setCompletionHandler(() {
      isPlaying.value = false;
      _stopTimer();
      currentPosition.value = totalDuration.value;
    });
    
    // Auto-start
    togglePlayPause();
  }

  void togglePlayPause() {
    isPlaying.value = !isPlaying.value;
    if (isPlaying.value) {
      _ttsService.speak(_textToSpeak);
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
