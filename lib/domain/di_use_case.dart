import 'package:get/get.dart';
import '../core/export.dart';
import 'use_cases/export.dart';

Future<void> initializeModelUseCasesDependencies() async {
  Get.lazyPut<UserManagementUseCase>(
    () => UserManagementUseCase(
      Get.find<UserManagementRepo>(),
    ),
    fenix: true,
  );

}
