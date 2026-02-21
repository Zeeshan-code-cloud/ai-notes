import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../../../utils/export.dart';
import '../../../widgets/export.dart';
import '../controller/audio_note_controller.dart';
import 'audio_note_play_view.dart';

class AudioNoteView extends GetView<AudioNoteController> {
  const AudioNoteView({super.key});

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
                    'Record your thoughts in one tap',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppColors.black,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: CustomText(
                    'Record your Meetings and voices',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                ),
                const SizedBox(height: 40),
                const Expanded(child: _IdleView()),
                const SizedBox(height: 24),
                _BottomControls(controller: controller),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _IdleView extends StatefulWidget {
  const _IdleView();

  @override
  State<_IdleView> createState() => _IdleViewState();
}

class _IdleViewState extends State<_IdleView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _rotationController;
  late final AudioNoteController _controller;
  Worker? _stateWorker;

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
      lowerBound: 0.0,
      upperBound: 1.0,
    );
    _controller = Get.find<AudioNoteController>();
    _stateWorker = ever<AudioNoteState>(_controller.state, _updateRotation);
    _updateRotation(_controller.state.value);
  }

  void _updateRotation(AudioNoteState state) {
    if (state == AudioNoteState.recording) {
      if (!_rotationController.isAnimating) {
        _rotationController.repeat();
      }
    } else {
      _rotationController.stop();
      _rotationController.value = 0.0;
    }
  }

  @override
  void dispose() {
    _stateWorker?.dispose();
    _rotationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 200,
          child: RotationTransition(
            turns: _rotationController,
            child: Image.asset(AppAssets.audioRecord, fit: BoxFit.contain),
          ),
        ),
        const SizedBox(height: 32),
        const _WaveformBar(),
      ],
    );
  }
}

class _WaveformBar extends StatelessWidget {
  const _WaveformBar();

  @override
  Widget build(BuildContext context) {
    final List<double> heights = <double>[24, 40, 32, 48, 28, 44, 30, 38, 26];

    return SizedBox(
      height: 72,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: heights
            .map(
              (double h) => AnimatedContainer(
                duration: const Duration(milliseconds: 400),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: 6,
                height: h,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: const LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: <Color>[Color(0xFF8B5CF6), Color(0xFFF973D1)],
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

class _BottomControls extends StatelessWidget {
  final AudioNoteController controller;

  const _BottomControls({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _CircleIconButton(icon: AppAssets.audioRepeat, onPressed: null),
          Obx(() {
            final AudioNoteState state = controller.state.value;
            final bool isRecording = state == AudioNoteState.recording;

            return GestureDetector(
              onTap: () {
                if (isRecording) {
                  final int recordedSeconds = controller.seconds.value;
                  controller.onRecordPressed();
                  if (recordedSeconds > 0) {
                    Get.to(
                      () => AudioNotePlayView(durationSeconds: recordedSeconds),
                    );
                  }
                } else {
                  controller.onRecordPressed();
                }
              },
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
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: <Color>[Color(0xFF8B5CF6), Color(0xFFF973D1)],
                      ),
                    ),
                    child: Center(
                      child: Icon(
                        isRecording ? Icons.pause_rounded : Icons.mic,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
          _CircleIconButton(
            icon: AppAssets.audioDelete,
            onPressed: controller.hasRecording
                ? controller.onDeletePressed
                : null,
          ),
        ],
      ),
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  final String icon;
  final VoidCallback? onPressed;

  const _CircleIconButton({required this.icon, this.onPressed});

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
