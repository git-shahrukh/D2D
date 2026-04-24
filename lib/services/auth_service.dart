import 'api_service.dart';

class AuthService {
  static Future<Map<String, dynamic>> login(
      String email, String password) async {
    return await ApiService.post(
      "/api/v1.0/auth/login",
      {
        "email": email,
        "password": password,
      },
    );

  }
}

