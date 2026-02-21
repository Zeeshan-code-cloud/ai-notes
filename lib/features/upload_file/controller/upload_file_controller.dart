import 'package:file_picker/file_picker.dart';
import 'package:get/get.dart';

import '../../../core/base/base_controller.dart';

class UploadFileController extends BaseController {
  final RxBool hasFileSelected = false.obs;
  final RxnString selectedFileName = RxnString();

  Future<void> selectFile() async {
    final FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: <String>['mp3', 'wav', 'm4a'],
    );

    if (result != null && result.files.isNotEmpty) {
      final PlatformFile file = result.files.single;
      selectedFileName.value = file.name;
      hasFileSelected.value = true;
    } else {
      selectedFileName.value = null;
      hasFileSelected.value = false;
    }
  }
}
