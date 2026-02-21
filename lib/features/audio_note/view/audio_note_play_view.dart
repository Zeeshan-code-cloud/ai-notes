import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

import '../../../utils/export.dart';
import '../../../widgets/export.dart';

class AudioNotePlayView extends StatefulWidget {
  final int durationSeconds;

  const AudioNotePlayView({
    super.key,
    required this.durationSeconds,
  });

  @override
  State<AudioNotePlayView> createState() => _AudioNotePlayViewState();
}

class _AudioNotePlayViewState extends State<AudioNotePlayView>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  Timer? _timer;
  int _elapsed = 0;
  bool _isPlaying = true;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
      lowerBound: 0.0,
      upperBound: 1.0,
    )..repeat(reverse: true);
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      if (!_isPlaying) {
        return;
      }
      if (_elapsed >= widget.durationSeconds) {
        _stopPlayback();
        return;
      }
      setState(() {
        _elapsed++;
      });
    });
  }

  void _togglePlayPause() {
    setState(() {
      _isPlaying = !_isPlaying;
      if (_isPlaying && _elapsed < widget.durationSeconds) {
        _startTimer();
        if (!_animationController.isAnimating) {
          _animationController.repeat(reverse: true);
        }
      } else {
        _timer?.cancel();
        _animationController.stop();
      }
    });
  }

  void _restartPlayback() {
    setState(() {
      _elapsed = 0;
      _isPlaying = true;
      _animationController.repeat(reverse: true);
      _startTimer();
    });
  }

  void _stopPlayback() {
    _timer?.cancel();
    _animationController.stop();
    setState(() {
      _isPlaying = false;
      _elapsed = widget.durationSeconds;
    });
  }

  String get _formattedTime {
    final int minutes = _elapsed ~/ 60;
    final int secs = _elapsed % 60;
    final String m = minutes.toString().padLeft(2, '0');
    final String s = secs.toString().padLeft(2, '0');
    return '$m : $s';
  }

  @override
  void dispose() {
    _timer?.cancel();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[Color(0xFFE6DFFF), Color(0xFFF7D9F5)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: AppUtils.screenPadding(context).copyWith(top: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const CustomAppBar(title: 'Audio Note'),
                const SizedBox(height: 24),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: CustomText(
                    'Today, I want to tell...',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: AppColors.black,
                    ),
                  ),
                ),
                const SizedBox(height: 40),
                AnimatedBuilder(
                  animation: _animationController,
                  builder: (BuildContext context, Widget? child) {
                    final double value = _animationController.value;
                    final double outerRadius = 110 + (value * 14);
                    final double middleRadius = 90 + (value * 10);

                    return SizedBox(
                      height: 240,
                      child: Center(
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Container(
                              width: outerRadius,
                              height: outerRadius,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  colors: <Color>[
                                    Color(0xFF8B5CF6),
                                    Color(0xFFF973D1),
                                  ],
                                ),
                              ),
                            ),
                            Container(
                              width: middleRadius,
                              height: middleRadius,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color:
                                    const Color(0xFF8B5CF6).withValues(alpha: 0.6),
                              ),
                            ),
                            Container(
                              width: 120,
                              height: 120,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: Color(0xFF4F46E5),
                              ),
                              child: Center(
                                child: CustomText(
                                  _formattedTime,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.only(bottom: 24),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _CircleIconButton(
                        icon: AppAssets.audioRepeat,
                        onPressed:
                            widget.durationSeconds > 0 ? _restartPlayback : null,
                      ),
                      GestureDetector(
                        onTap:
                            widget.durationSeconds > 0 ? _togglePlayPause : null,
                        child: Container(
                          width: 82,
                          height: 82,
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Container(
                              width: 62,
                              height: 62,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  colors: <Color>[
                                    Color(0xFF8B5CF6),
                                    Color(0xFFF973D1),
                                  ],
                                ),
                              ),
                              child: Center(
                                child: Icon(
                                  _isPlaying
                                      ? Icons.pause_rounded
                                      : Icons.play_arrow_rounded,
                                  color: Colors.white,
                                  size: 30,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      _CircleIconButton(
                        icon: AppAssets.audioDelete,
                        onPressed:
                            widget.durationSeconds > 0 ? _stopPlayback : null,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  final String icon;
  final VoidCallback? onPressed;

  const _CircleIconButton({
    required this.icon,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: onPressed == null ? 0.4 : 1,
      child: GestureDetector(
        onTap: onPressed,
        child: Container(
          width: 52,
          height: 52,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: SvgPicture.asset(icon),
        ),
      ),
    );
  }
}

