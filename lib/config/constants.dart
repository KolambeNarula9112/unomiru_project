import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:jwt_decoder/jwt_decoder.dart';

import '../views/screen/started_screen.dart';

enum OTPPlatform { phone, email }

class Constants {
  static const String _tokenKey = 'auth_token';

  // Save token to SharedPreferences
  static Future<void> saveToken(String token) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    debugPrint('Token saved: $token');
  }

  // Get token from SharedPreferences
  static Future<String?> getToken() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_tokenKey);
    debugPrint('Retrieved token: $token');
    return token;
  }

  static Future<bool> isTokenExpired() async {
    final token = await getToken();
    debugPrint('Token: $token');

    if (token == null) {
      debugPrint('Token is null, considering it expired.');
      return true;
    }

    final isExpired = JwtDecoder.isExpired(token);
    debugPrint('Token is expired: $isExpired');

    return isExpired;
  }

  static Future<void> checkTokenAndRedirect(BuildContext context) async {
    final isExpired = await isTokenExpired();
    if (isExpired) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const StartedScreen()),
        (route) => false,
      );
    }
  }

// Local logout and clear the token
  static Future<void> logout(BuildContext context) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove('username');
    await prefs.remove('email');
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const StartedScreen()),
      (route) => false,
    );

    debugPrint('User logged out.');
  }
}
