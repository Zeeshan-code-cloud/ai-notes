import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:open_filex/open_filex.dart';

import '../../../core/base/base_controller.dart';
import '../../../core/services/gemini_service.dart';
import '../../ai_chat/export.dart';

import '../../history/models/meeting_history_model.dart';
import '../../history/repository/history_repository.dart';
import '../../../core/services/usage_service.dart';
import '../../../core/routes/app_routes.dart';

class TextResultController extends BaseController {
  final GeminiService _geminiService = GeminiServiceImpl();
  final HistoryRepository _historyRepository = HistoryRepositoryImpl();
  final UsageService _usageService = UsageService();

  final RxString transcript = ''.obs;
  final RxString summary = ''.obs;
  final RxString originalSummary = ''.obs;
  final RxString title = ''.obs;
  final Rx<MeetingType> sourceType = MeetingType.generated.obs;
  final RxBool isSummarizing = false.obs;
  final RxBool isTranslating = false.obs;
  final RxBool isShowingTranslated = false.obs;
  final RxInt selectedTab = 0.obs;
  final RxBool isEditing = false.obs;
  final RxBool _isInitialSaveDone = false.obs;
  final RxList<String> keyInsights = <String>[].obs;
  final RxString translatedSummary = ''.obs;
  final RxString lastTranslatedLanguage = ''.obs;
  final RxString _currentHistoryId = ''.obs;

  final TextEditingController summaryEditController = TextEditingController();

  void setTranscript(String value) {
    transcript.value = value;
  }

   void setInitialData({
    required String transcript,
    String? summary,
    String? title,
    MeetingType type = MeetingType.generated,
    bool fromHistory = false,
    List<String>? insights,
  }) {
    if (_isInitialSaveDone.value) return;
    
    this.transcript.value = transcript;
    sourceType.value = type;
    
    if (summary != null) {
      this.summary.value = summary;
      this.originalSummary.value = summary;
      summaryEditController.text = summary;
    }

    if (insights != null) {
      keyInsights.assignAll(insights);
    }
    
    if (title != null) {
      this.title.value = title;
    } else {
      // Default title based on type
      this.title.value = _getDefaultTitle(type);
    }
    
    _saveToHistory();
    _isInitialSaveDone.value = true;
    selectedTab.value = 0;

    // Trigger summary generation if summary is empty and NOT from history
    if (!fromHistory && this.summary.value.isEmpty) {
      generateSummary();
    }
  }

  String _getDefaultTitle(MeetingType type) {
    switch (type) {
      case MeetingType.recording:
        return 'Audio Recording';
      case MeetingType.upload:
        return 'Uploaded File';
      case MeetingType.generated:
        return 'Pasted Text';
      default:
        return 'AI Meeting';
    }
  }

  Future<void> generateSummary() async {
    if (summary.value.isNotEmpty || isSummarizing.value || transcript.value.trim().isEmpty) return;

    if (sourceType.value == MeetingType.generated) {
      if (await _usageService.isLimitReached()) {
        Get.toNamed(AppRoutes.subscription);
        return;
      }
    }

    isSummarizing.value = true;
    try {
      final result =
          await _geminiService.summarizeWithInsights(transcript.value);
      summary.value = result['summary'];
      keyInsights.assignAll(List<String>.from(result['insights'] ?? []));
      originalSummary.value = summary.value;
      summaryEditController.text = summary.value;

      if (sourceType.value == MeetingType.generated) {
        await _usageService.incrementUsageCount();
      }

      // Auto-generate title and save to history
      title.value = await _geminiService.generateTitle(summary.value);
      _saveToHistory();
    } catch (e) {
      print('Failed to summarize: $e');
      Get.snackbar('Error', 'Failed to generate summary: $e');
    } finally {
      isSummarizing.value = false;
    }
  }

  Future<void> _saveToHistory() async {
    try {
      if (_currentHistoryId.value.isEmpty) {
        _currentHistoryId.value = DateTime.now().millisecondsSinceEpoch.toString();
      }

      final historyItem = MeetingHistoryModel(
        id: _currentHistoryId.value,
        title: title.value,
        summary: summary.value.isNotEmpty
            ? summary.value
            : 'No summary generated yet.',
        fullTranscript: transcript.value,
        keyInsights: keyInsights.toList(),
        createdAt: DateTime.now(),
        type: sourceType.value,
        iconType: _getIconType(sourceType.value),
      );
      await _historyRepository.saveHistory(historyItem);
    } catch (e) {
      print('Failed to save history: $e');
    }
  }

  String _getIconType(MeetingType type) {
    switch (type) {
      case MeetingType.recording:
        return 'mic';
      case MeetingType.upload:
        return 'upload';
      case MeetingType.generated:
        return 'description';
      default:
        return 'mic';
    }
  }

  void toggleEditMode() {
    if (isEditing.value) {
      summary.value = summaryEditController.text;
      if (isShowingTranslated.value) {
        translatedSummary.value = summary.value;
      } else {
        originalSummary.value = summary.value;
      }
      _saveToHistory();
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

      final result = await OpenFilex.open(file.path);
      
      if (result.type != ResultType.done) {
        Get.snackbar(
          'Exported Successfully', 
          'Saved to your files but could not open automatically: ${result.message}',
          duration: const Duration(seconds: 4),
        );
      }
    } catch (e) {
      print('Failed to export PDF: $e');
      Get.snackbar('Error', 'Failed to export PDF: $e');
    }
  }

  Future<void> translateSummary(String language) async {
    if (summary.value.isEmpty || isTranslating.value) return;

    // Check if we already have the translation for this language
    if (lastTranslatedLanguage.value == language &&
        translatedSummary.value.isNotEmpty) {
      summary.value = translatedSummary.value;
      summaryEditController.text = summary.value;
      isShowingTranslated.value = true;
      _saveToHistory();
      return;
    }

    isTranslating.value = true;
    try {
      final translatedText = await _geminiService.translate(
        originalSummary.value,
        language,
      );
      translatedSummary.value = translatedText;
      lastTranslatedLanguage.value = language;
      summary.value = translatedText;
      summaryEditController.text = summary.value;
      isShowingTranslated.value = true;
      _saveToHistory();
    } catch (e) {
      print('Failed to translate: $e');
      Get.snackbar('Error', 'Failed to translate summary: $e');
    } finally {
      isTranslating.value = false;
    }
  }

  void toggleLanguage() {
    if (isShowingTranslated.value) {
      summary.value = originalSummary.value;
      summaryEditController.text = summary.value;
      isShowingTranslated.value = false;
    } else if (translatedSummary.value.isNotEmpty) {
      summary.value = translatedSummary.value;
      summaryEditController.text = summary.value;
      isShowingTranslated.value = true;
    }
    _saveToHistory();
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
