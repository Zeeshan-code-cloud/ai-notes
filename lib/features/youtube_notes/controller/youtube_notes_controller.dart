import 'package:get/get.dart';

import '../../../core/base/base_controller.dart';
import '../../../core/services/export.dart';
import '../../../core/services/usage_service.dart';
import '../../../core/routes/app_routes.dart';
import '../../history/models/meeting_history_model.dart';
import '../../text_result/export.dart';

class YoutubeNotesController extends BaseController {
  final RxString youtubeUrl = ''.obs;
  final RxBool isLoading = false.obs;
  final RxString transcriptText = ''.obs;
  final RxString errorMessage = ''.obs;

  final YoutubeTranscriptService _transcriptService =
      YoutubeTranscriptServiceImpl();
  final UsageService _usageService = UsageService();

  void onUrlChanged(String value) {
    youtubeUrl.value = value;
  }

  Future<void> generateNotes() async {
    final String url = youtubeUrl.value.trim();

    if (url.isEmpty) {
      errorMessage.value = 'Please paste a YouTube link.';
      transcriptText.value = '';
      return;
    }

    final String? videoId = _extractVideoId(url);

    if (videoId == null || videoId.isEmpty) {
      errorMessage.value = 'Invalid YouTube URL.';
      transcriptText.value = '';
      return;
    }

    if (await _usageService.isLimitReached()) {
      Get.toNamed(AppRoutes.subscription);
      return;
    }

    isLoading.value = true;
    errorMessage.value = '';

    try {
      final String transcript = await _transcriptService.fetchTranscript(
        videoId,
      );
      transcriptText.value = transcript;
      
      await _usageService.incrementUsageCount();

      Get.to(
        () => TextResultView(
          originalText: transcriptText.value,
          type: MeetingType.generated,
        ),
        binding: TextResultBinding(),
      );
    } catch (_) {
      errorMessage.value =
          'Failed to fetch transcript. Please try again later.';
      transcriptText.value = '';
    } finally {
      isLoading.value = false;
    }
  }

  String? _extractVideoId(String input) {
    final String trimmed = input.trim();

    final RegExp idRegExp = RegExp(r'^[a-zA-Z0-9_-]{10,}$');
    if (!trimmed.startsWith('http') && idRegExp.hasMatch(trimmed)) {
      return trimmed;
    }

    Uri? uri;
    try {
      uri = Uri.parse(trimmed);
    } catch (_) {
      return null;
    }

    if (uri.host.contains('youtu.be')) {
      if (uri.pathSegments.isNotEmpty) {
        return uri.pathSegments.first;
      }
    }

    if (uri.host.contains('youtube.com')) {
      if (uri.pathSegments.contains('shorts') && uri.pathSegments.length >= 2) {
        final int index = uri.pathSegments.indexOf('shorts');
        if (index != -1 && uri.pathSegments.length > index + 1) {
          return uri.pathSegments[index + 1];
        }
      }

      final String? vParam = uri.queryParameters['v'];
      if (vParam != null && vParam.isNotEmpty) {
        return vParam;
      }

      if (uri.pathSegments.isNotEmpty) {
        return uri.pathSegments.last;
      }
    }

    return null;
  }
}
