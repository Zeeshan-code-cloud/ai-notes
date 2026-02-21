import 'package:dartz/dartz.dart';
import '../../export.dart';

mixin UserManagementRepo {

  String getUserId();

  ///Is User Logged In
  bool getUserLoggedInStatus();

  ///InitiatePhoneLogin
  // Future<Either<AppError, LoginModel>> loginUser({
  //   required String email,
  //   required String password,
  // });
  //
  // Future<Either<AppError, UserModel>> getUser();

}
