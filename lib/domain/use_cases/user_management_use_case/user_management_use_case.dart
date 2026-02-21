import 'package:dartz/dartz.dart';

import '../../../core/export.dart';

class UserManagementUseCase {
  UserManagementRepo userManagementRepo;

  UserManagementUseCase(this.userManagementRepo);

  String getUserId() {
    return userManagementRepo.getUserId();
  }

  bool getUserLoggedInStatus() {
    return userManagementRepo.getUserLoggedInStatus();
  }

  // Future<Either<AppError, LoginModel>> loginUser({
  //   required String email,
  //   required String password,
  // }) async {
  //   final response = await userManagementRepo.loginUser(
  //     email: email,
  //     password: password,
  //   );
  //   return response.fold(
  //     (error) {
  //       return Left(error);
  //     },
  //     (success) {
  //       return Right(success);
  //     },
  //   );
  // }
  //
  // Future<Either<AppError, UserModel>> getUser() async {
  //   final response = await userManagementRepo.getUser();
  //   return response.fold(
  //         (error) {
  //       return Left(error);
  //     },(success) {
  //       return Right(success);
  //     },
  //   );
  // }
}
