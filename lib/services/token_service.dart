// class TokenService {
//   static String? _token;
//   static String? _userId;
//   static String? _clientId;

//   // TOKEN
//   static void setToken(String token) {
//     _token = token;
//   }

//   static String? getToken() {
//     return _token;
//   }

//   // USER ID
//   static void setUserId(String id) {
//     _userId = id;
//   }

//   static String? getUserId() {
//     return _userId;
//   }

//   // CLIENT ID (used in survey API)
//   static void setClientId(String id) {
//     _clientId = id;
//   }

//   static String? getClientId() {
//     return _clientId;
//   }

//   // CLEAR ALL
//   static void clear() {
//     _token = null;
//     _userId = null;
//     _clientId = null;
//   }
// }
import 'package:shared_preferences/shared_preferences.dart';

class TokenService {
  static const String _tokenKey = "token";
  static const String _userIdKey = "userId";
  static const String _clientIdKey = "clientId";

  // SAVE TOKEN
  static Future<void> setToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  // USER ID
  static Future<void> setUserId(String id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userIdKey, id);
  }

  static Future<String?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userIdKey);
  }

  // CLIENT ID
  static Future<void> setClientId(String id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_clientIdKey, id);
  }

  static Future<String?> getClientId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_clientIdKey);
  }

  // CLEAR ALL
  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}