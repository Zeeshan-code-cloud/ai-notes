import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../../../utils/export.dart';
import '../../../widgets/export.dart';
import '../controller/youtube_notes_controller.dart';

class YoutubeNotesView extends GetView<YoutubeNotesController> {
  const YoutubeNotesView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[
              Color(0x52E6DFFF),
              Color(0x52E6DFFF),
              Color(0xFF8B5CF6).withValues(alpha: 0.5),
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: AppUtils.screenPadding(context).copyWith(top: 14),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const CustomAppBar(title: 'YouTube Notes'),
                  const SizedBox(height: 24),
                  const CustomText(
                    'You Tube Note',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const CustomText(
                    'Turn any Video into actionable notes',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                  const SizedBox(height: 24),
                  _UrlInputField(),
                  const SizedBox(height: 16),
                  Obx( () {
                      return CustomButton(
                        label: controller.isLoading.value ?'Generating...' : 'Generates Notes',
                        borderRadius: 15,
                        onPressed: () => controller.generateNotes(),
                      );
                    }
                  ),
                  // const SizedBox(height: 16),
                  // Obx(
                  //   () {
                  //     if (controller.isLoading.value) {
                  //       return const Center(
                  //         child: Padding(
                  //           padding: EdgeInsets.symmetric(vertical: 8),
                  //           child: CircularProgressIndicator(),
                  //         ),
                  //       );
                  //     }
                  //
                  //     if (controller.errorMessage.value.isNotEmpty) {
                  //       return Padding(
                  //         padding: const EdgeInsets.symmetric(vertical: 8),
                  //         child: CustomText(
                  //           controller.errorMessage.value,
                  //           style: const TextStyle(
                  //             color: Colors.red,
                  //             fontSize: 14,
                  //             fontWeight: FontWeight.w500,
                  //           ),
                  //         ),
                  //       );
                  //     }
                  //
                  //     if (controller.transcriptText.value.isEmpty) {
                  //       return const SizedBox.shrink();
                  //     }
                  //
                  //     return ConstrainedBox(
                  //       constraints: const BoxConstraints(
                  //         maxHeight: 200,
                  //       ),
                  //       child: Container(
                  //         width: double.infinity,
                  //         padding: const EdgeInsets.all(16),
                  //         decoration: BoxDecoration(
                  //           color: Colors.white.withValues(alpha: 0.8),
                  //           borderRadius: BorderRadius.circular(18),
                  //           border:
                  //               Border.all(color: const Color(0xFFE5E7EB)),
                  //         ),
                  //         child: SingleChildScrollView(
                  //           child: CustomText(
                  //             controller.transcriptText.value,
                  //             style: const TextStyle(
                  //               fontSize: 14,
                  //               fontWeight: FontWeight.w400,
                  //               color: Color(0xFF111827),
                  //             ),
                  //           ),
                  //         ),
                  //       ),
                  //     );
                  //   },
                  // ),
                  const SizedBox(height: 16),
                  _HowItWorksCard(),
                  const SizedBox(height: 64),
                  _PlayPreview(),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _UrlInputField extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final YoutubeNotesController controller =
        Get.find<YoutubeNotesController>();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(
            Icons.link_rounded,
            color: AppColors.black.withValues(alpha: 0.6),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              onChanged: controller.onUrlChanged,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
              decoration: const InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: 'Paste YouTube link here..',
                hintStyle: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: Color(0xFF9CA3AF),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HowItWorksCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.white),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Row(
            children: [
              Icon(Icons.auto_awesome_rounded, color: Color(0xFF8B5CF6)),
              SizedBox(width: 8),
              CustomText(
                'How it works',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Colors.black,
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          CustomText(
            'Our AI will automatically transcribe the audio from '
            'the video and provide you with a structured summary, '
            'key takeaways, and action items.',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w400,
              color: Color(0xFF6B7280),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlayPreview extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Center(
        child: SvgPicture.asset(
          AppAssets.homeQuickYoutubeNotes,
          width: 192,
          height: 135,
          colorFilter: ColorFilter.mode(
            AppColors.white.withValues(alpha: 0.3),
            BlendMode.srcIn,
          ),
        ),
      ),
    );
  }
}
