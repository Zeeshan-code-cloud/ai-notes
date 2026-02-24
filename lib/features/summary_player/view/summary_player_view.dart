import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../utils/export.dart';
import '../../../widgets/export.dart';
import '../controller/summary_player_controller.dart';

class SummaryPlayerView extends GetView<SummaryPlayerController> {
  const SummaryPlayerView({super.key});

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
              children: [
                const CustomAppBar(title: 'Listen Summary'),
                const Spacer(),
                Image.asset(AppAssets.audioRecord, fit: BoxFit.contain),
                const Spacer(),
                _PlayerControls(controller: controller),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PlayerControls extends StatelessWidget {
  final SummaryPlayerController controller;

  const _PlayerControls({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Obx(
          () => Column(
            children: [
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 4,
                  thumbShape: const RoundSliderThumbShape(
                    enabledThumbRadius: 6,
                  ),
                  overlayShape: const RoundSliderOverlayShape(
                    overlayRadius: 14,
                  ),
                  activeTrackColor: const Color(0xFF8B5CF6),
                  inactiveTrackColor: const Color(
                    0xFF8B5CF6,
                  ).withValues(alpha: 0.2),
                  thumbColor: Colors.white,
                ),
                child: Slider(
                  value: controller.currentPosition.value.inSeconds.toDouble(),
                  max: controller.totalDuration.value.inSeconds.toDouble(),
                  onChanged: (value) => controller.seek(value),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CustomText(
                      controller.formatDuration(
                        controller.currentPosition.value,
                      ),
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF6B7280),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    CustomText(
                      controller.formatDuration(controller.totalDuration.value),
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF6B7280),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _CircleIconButton(
              icon: Icons.replay_10_rounded,
              onPressed: () => controller.skipBackward(),
              size: 48,
            ),
            const SizedBox(width: 32),
            Obx(
              () => GestureDetector(
                onTap: () => controller.togglePlayPause(),
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [Color(0xFF8B5CF6), Color(0xFFF973D1)],
                    ),
                  ),
                  child: Icon(
                    controller.isPlaying.value
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                    color: Colors.white,
                    size: 40,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 32),
            _CircleIconButton(
              icon: Icons.forward_10_rounded,
              onPressed: () => controller.skipForward(),
              size: 48,
            ),
          ],
        ),
      ],
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;
  final double size;

  const _CircleIconButton({
    required this.icon,
    required this.onPressed,
    this.size = 40,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFF8B5CF6).withValues(alpha: 0.15),
        ),
        child: Icon(icon, color: const Color(0xFF8B5CF6), size: size * 0.6),
      ),
    );
  }
}
