import 'package:file_picker/file_picker.dart';
import 'package:get/get.dart';

import '../../../core/base/base_controller.dart';
import '../../../core/services/gemini_service.dart';
import '../../history/models/meeting_history_model.dart';
import '../../text_result/export.dart';

class UploadFileController extends BaseController {
  final GeminiService _geminiService = GeminiServiceImpl();
  final RxBool hasFileSelected = false.obs;
  final RxnString selectedFileName = RxnString();
  final RxnString selectedFilePath = RxnString();
  final RxBool isLoading = false.obs;

  Future<void> selectFile() async {
    final FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: <String>['mp3', 'wav', 'm4a'],
    );

    if (result != null && result.files.isNotEmpty) {
      final PlatformFile file = result.files.single;
      selectedFileName.value = file.name;
      selectedFilePath.value = file.path;
      hasFileSelected.value = true;
    } else {
      selectedFileName.value = null;
      selectedFilePath.value = null;
      hasFileSelected.value = false;
    }
  }

  Future<void> continueToSummary() async {
    if (selectedFilePath.value == null || isLoading.value) return;

    isLoading.value = true;
    try {
      final transcription = await _geminiService.transcribeAudio(selectedFilePath.value!);
      
      Get.to(
        () => TextResultView(
          originalText: transcription,
          type: MeetingType.upload,
        ),
        binding: TextResultBinding(),
      );
    } catch (e) {
      Get.snackbar('Error', 'Failed to transcribe audio: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
