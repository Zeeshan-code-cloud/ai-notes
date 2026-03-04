import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../core/base/base_controller.dart';
import '../../../core/services/gemini_service.dart';
import '../../ai_chat/export.dart';

class TextResultController extends BaseController {
  final GeminiService _geminiService = GeminiServiceImpl();
  final RxString transcript = ''.obs;
  final RxString summary = ''.obs;
  final RxBool isSummarizing = false.obs;
  final RxBool isTranslating = false.obs;
  final RxInt selectedTab = 0.obs;
  final RxBool isEditing = false.obs;

  final TextEditingController summaryEditController = TextEditingController();

  void setTranscript(String value) {
    transcript.value = value;
  }

  Future<void> generateSummary() async {
    if (summary.value.isNotEmpty || isSummarizing.value) return;

    isSummarizing.value = true;
    try {
      summary.value = await _geminiService.summarize(transcript.value);
      summaryEditController.text = summary.value;
    } catch (e) {
      print('Failed to summarize: $e');
      Get.snackbar('Error', 'Failed to generate summary: $e');
    } finally {
      isSummarizing.value = false;
    }
  }

  void toggleEditMode() {
    if (isEditing.value) {
      summary.value = summaryEditController.text;
    } else {
      summaryEditController.text = summary.value;
    }
    isEditing.value = !isEditing.value;
  }

  Future<void> exportToPdf() async {
    if (summary.value.isEmpty) {
      Get.snackbar('Warning', 'No summary available to export.');
      return;
    }

    try {
      final pdf = pw.Document();
      pdf.addPage(
        pw.Page(
          build: (pw.Context context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'Meeting Summary',
                  style: pw.TextStyle(
                    fontSize: 24,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 20),
                pw.Text(summary.value),
              ],
            );
          },
        ),
      );

      final directory = await getApplicationDocumentsDirectory();
      final file = File(
        '${directory.path}/meeting_summary_${DateTime.now().millisecondsSinceEpoch}.pdf',
      );
      await file.writeAsBytes(await pdf.save());

      Get.snackbar('Success', 'PDF exported to ${file.path}');
      print('PDF exported to: ${file.path}');
    } catch (e) {
      print('Failed to export PDF: $e');
      Get.snackbar('Error', 'Failed to export PDF: $e');
    }
  }

  Future<void> translateSummary(String language) async {
    if (summary.value.isEmpty || isTranslating.value) return;

    isTranslating.value = true;
    try {
      final translatedText = await _geminiService.translate(
        summary.value,
        language,
      );
      summary.value = translatedText;
    } catch (e) {
      print('Failed to translate: $e');
      Get.snackbar('Error', 'Failed to translate summary: $e');
    } finally {
      isTranslating.value = false;
    }
  }

  void onTabChanged(int index) {
    selectedTab.value = index;
    if (index == 1 && summary.value.isEmpty) {
      generateSummary();
    }
  }

  Future<void> goToChat() async {
    // Ensure summary exists if we're going to chat from transcript?
    // User requested "summary tab triggers summary automatically"
    // "chat functionality in summary tab"

    final contextText = transcript.value;
    final currentSummary = summary.value.isNotEmpty
        ? summary.value
        : "Summary is being generated...";

    // Get AI Chat Controller and set context
    AiChatBinding().dependencies();
    final aiChatController = Get.find<AiChatController>();
    aiChatController.setInitialContext(contextText, currentSummary);

    // Navigate to Chat View
    Get.to(() => const AiChatView(), binding: AiChatBinding());
  }
}
