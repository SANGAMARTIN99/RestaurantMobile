import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static Future<void> setAuthData({
    required Map<String, dynamic> user,
    required Map<String, dynamic> profile,
    required String accessToken,
    required String refreshToken,
  }) async {
    await _prefs?.setString('accessToken', accessToken);
    await _prefs?.setString('refreshToken', refreshToken);
    await _prefs?.setString('user', jsonEncode(user));
    await _prefs?.setString('profile', jsonEncode(profile));
  }

  static String? getAccessToken() => _prefs?.getString('accessToken');

  static String? getRefreshToken() => _prefs?.getString('refreshToken');

  static Map<String, dynamic>? getUser() {
    String? userStr = _prefs?.getString('user');
    if (userStr != null) {
      return jsonDecode(userStr);
    }
    return null;
  }

  static Map<String, dynamic>? getProfile() {
    String? profileStr = _prefs?.getString('profile');
    if (profileStr != null) {
      return jsonDecode(profileStr);
    }
    return null;
  }

  static Future<void> logout() async {
    await _prefs?.remove('accessToken');
    await _prefs?.remove('refreshToken');
    await _prefs?.remove('user');
    await _prefs?.remove('profile');
  }

  static bool isAuthenticated() {
    String? token = getAccessToken();
    return token != null && token.isNotEmpty;
  }
}
