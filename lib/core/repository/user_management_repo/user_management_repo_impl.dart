import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../services/export.dart';
import 'user_management_repo.dart';

class UserManagementRepoImpl implements UserManagementRepo {
  final StorageRepo _storageRepo;
  final NetworkHelper _networkHelper;
  final EndPoints _endPoints;
  final SharedPreferences sharedPreferences;

  UserManagementRepoImpl(
    this._storageRepo,
    this._networkHelper,
    this._endPoints,
    this.sharedPreferences,
  );

  @override
  String getUserId() {
    String uid = _storageRepo.getString(StorageKeys.uid) ?? "";
    return uid;
  }

  @override
  bool getUserLoggedInStatus() {
    return _storageRepo.getBool(StorageKeys.isUserLoggedIn) ?? false;
  }

  // @override
  // Future<Either<AppError, LoginModel>> loginUser({
  //   required String email,
  //   required String password,
  // }) async {
  //   try {
  //     final response = await _networkHelper.post(
  //       _endPoints.login,
  //       body: {"email": email, "password": password},
  //     );
  //     LoginModel model = LoginModel();
  //     if (response.statusCode >= 200 && response.statusCode <= 299) {
  //       model = LoginModel.fromJson(jsonDecode(response.body));
  //       _storageRepo.setString(StorageKeys.token, model.token ?? "");
  //       _storageRepo.setString(StorageKeys.uid, model.user?.id ?? "");
  //       _storageRepo.setBool(StorageKeys.isUserLoggedIn, true);
  //       return Right(model);
  //     }
  //     return Left(AppError(title: response.statusCode.toString()));
  //   } catch (e) {
  //     return Left(AppError(title: e.toString()));
  //   }
  // }
  //
  // @override
  // Future<Either<AppError, UserModel>> getUser() async {
  //   try {
  //     final response = await _networkHelper.get(
  //       _endPoints.getUser(id: getUserId()),
  //     );
  //     UserModel model = UserModel();
  //     if (response.statusCode >= 200 && response.statusCode <= 299) {
  //       model = UserModel.fromJson(jsonDecode(response.body));
  //       _storageRepo.setString(
  //         StorageKeys.userProfile,
  //         jsonEncode(model.toJson()),
  //       );
  //       return Right(model);
  //     }
  //     return Left(AppError(title: response.statusCode.toString()));
  //   } catch (e) {
  //     return Left(AppError(title: e.toString()));
  //   }
  // }
}
