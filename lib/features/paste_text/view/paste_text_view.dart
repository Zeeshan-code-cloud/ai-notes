import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../../../utils/export.dart';
import '../../../widgets/export.dart';
import '../../history/models/meeting_history_model.dart';
import '../controller/paste_text_controller.dart';
import '../../text_result/export.dart' hide SizedBox, CustomText;

class PasteTextView extends GetView<PasteTextController> {
  const PasteTextView({super.key});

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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const CustomAppBar(title: 'Paste your Text'),
                const SizedBox(height: 24),
                const CustomText(
                  'Paste Your Text',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 4),
                const CustomText(
                  'Enter your meeting notes or any text you’d\nlike to summarize below.',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: Color(0xFF6B7280),
                  ),
                ),
                const SizedBox(height: 24),
                _TextInputCard(),
                const SizedBox(height: 24),
                Obx(
                  () => CustomButton(
                    label: 'Summarize',
                    borderRadius: 15,
                    onPressed: controller.canSummarize
                        ? () {
                            Get.to(
                              () => TextResultView(
                                originalText: controller.text.value,
                                type: MeetingType.generated,
                              ),
                              binding: TextResultBinding(),
                            );
                          }
                        : null,
                  ),
                ),
                const SizedBox(height: 8),
                const Center(
                  child: CustomText(
                    'The AI will process your text to extract key insights.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: Color(0xFF6B7280),
                    ),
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

class _TextInputCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final PasteTextController controller = Get.find<PasteTextController>();

    return Expanded(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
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
          children: [
            Expanded(
              child: Stack(
                children: [
                  TextField(
                    maxLines: null,
                    expands: true,
                    onChanged: controller.onTextChanged,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                    ),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      hintText: 'Type or Paste a text',
                      hintStyle: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        color: Color(0xFF9CA3AF),
                      ),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Center(
                      child: SvgPicture.asset(
                        AppAssets.clearText,
                        width: 24,
                        height: 24,
                        colorFilter: const ColorFilter.mode(
                          Color(0xFFF973D1),
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: Obx(
                () => CustomText(
                  '${controller.length}/200',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: Color(0xFF9CA3AF),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
