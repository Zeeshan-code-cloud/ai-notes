import 'dart:async';
import 'package:get/get.dart';
import '../../../core/base/base_controller.dart';

class SummaryPlayerController extends BaseController {
  final RxBool isPlaying = false.obs;
  final Rx<Duration> currentPosition = Duration.zero.obs;
  final Rx<Duration> totalDuration = const Duration(minutes: 3, seconds: 40).obs;
  
  Timer? _timer;

  void togglePlayPause() {
    isPlaying.value = !isPlaying.value;
    if (isPlaying.value) {
      _startTimer();
    } else {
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
