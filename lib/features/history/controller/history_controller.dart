import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';
import 'package:timeago/timeago.dart' as timeago;

import '../../../core/base/base_controller.dart';
import '../../text_result/export.dart';
import '../models/meeting_history_model.dart';
import '../repository/history_repository.dart';

class HistoryController extends BaseController {
  final HistoryRepository _repository = HistoryRepositoryImpl();
  final RxList<MeetingHistoryModel> items = <MeetingHistoryModel>[].obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadHistory();
  }

  // Refresh history every time the screen is potentially shown
  void refreshHistory() => loadHistory();

  Future<void> loadHistory() async {
    isLoading.value = true;
    try {
      final history = await _repository.getAllHistory();
      items.assignAll(history);
    } catch (e) {
      Get.snackbar('Error', 'Failed to load history: $e');
    } finally {
      isLoading.value = false;
    }
  }

  String getRelativeTime(DateTime dateTime) {
    return timeago.format(dateTime);
  }

  String getSubtitle(String summary) {
    if (summary.length <= 60) return summary;
    return '${summary.substring(0, 57)}...';
  }

  int getTypeIndex(MeetingType type) {
    switch (type) {
      case MeetingType.recording:
        return 0;
      case MeetingType.generated:
        return 1;
      case MeetingType.upload:
        return 3;
      default:
        return 0;
    }
  }

  void openMeeting(MeetingHistoryModel item) {
    Get.to(
      () => TextResultView(
        originalText: item.fullTranscript,
        initialSummary: item.summary,
        initialTitle: item.title,
        fromHistory: true,
        insights: item.keyInsights,
      ),
      binding: TextResultBinding(),
    );
  }

  Future<void> deleteMeeting(String id) async {
    try {
      await _repository.deleteHistory(id);
      items.removeWhere((item) => item.id == id);
      Get.snackbar('Success', 'Meeting deleted successfully');
    } catch (e) {
      Get.snackbar('Error', 'Failed to delete meeting');
    }
  }

  Future<void> shareMeeting(
      BuildContext context,
      MeetingHistoryModel item,
      ) async {
    final text = 'Meeting: ${item.title}\n\nSummary:\n${item.summary}';

    final box = context.findRenderObject() as RenderBox;

    await Share.share(
      text,
      sharePositionOrigin: box.localToGlobal(Offset.zero) & box.size,
    );
  }
}
