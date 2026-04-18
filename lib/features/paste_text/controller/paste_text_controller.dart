import 'package:get/get.dart';

import '../../../core/base/base_controller.dart';
import '../../../core/services/usage_service.dart';
import '../../../widgets/subscription_dialog.dart';
import '../../history/models/meeting_history_model.dart';
import '../../text_result/export.dart';

class PasteTextController extends BaseController {
  final UsageService _usageService = UsageService();
  final RxString text = ''.obs;

  void onTextChanged(String value) {
    text.value = value;
  }

  int get length => text.value.length;

  bool get canSummarize => text.value.trim().isNotEmpty;

  Future<void> summarizeText() async {
    if (!canSummarize) return;

    if (length > 200) {
      final bool isPremium = await _usageService.isPremium();
      if (!isPremium) {
        SubscriptionDialog.show(
          title: 'Premium Feature',
          message:
              'Summarizing text longer than 200 characters is a premium feature. Subscribe now to unlock unlimited character count!',
        );
        return;
      }
    }

    Get.to(
      () => TextResultView(
        originalText: text.value,
        type: MeetingType.generated,
      ),
      binding: TextResultBinding(),
    );
  }
}

