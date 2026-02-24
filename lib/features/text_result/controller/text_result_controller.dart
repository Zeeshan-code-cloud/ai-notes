import 'package:get/get.dart';

import '../../../core/base/base_controller.dart';
import '../../../core/services/open_router_service.dart';
import '../../ai_chat/export.dart';

class TextResultController extends BaseController {
  final OpenRouterService _openRouterService = OpenRouterServiceImpl();
  final RxString text = ''.obs;
  final RxBool isSummarizing = false.obs;

  void setText(String value) {
    text.value = value;
  }

  Future<void> summarizeAndGoToChat() async {
    if (isSummarizing.value) return;

    isSummarizing.value = true;
    try {
      final summary = await _openRouterService.summarize(text.value);

      // Get AI Chat Controller and set context
      AiChatBinding().dependencies();
      final aiChatController = Get.find<AiChatController>();
      aiChatController.setInitialContext(text.value, summary);

      // Navigate to Chat View
      Get.to(() => const AiChatView(), binding: AiChatBinding());
    } catch (e) {
      Get.snackbar('Error', 'Failed to summarize: $e');
    } finally {
      isSummarizing.value = false;
    }
  }
}
