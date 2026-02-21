import '../export.dart';

class EndPoints {
  static String get baseUrl => getUrl();
  String login = '$baseUrl/auth/tokens/login';

  String getUser({required String id}){
    return '$baseUrl/users/$id';
  }
}
