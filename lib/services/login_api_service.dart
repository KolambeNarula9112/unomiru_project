import 'dart:convert';
import 'package:http/http.dart' as http;

class LoginAPIService {
  static String baseUrl = 'https://services.unomiru.com/api';

  static Future<http.Response> login({required String email}) async {
    final response = await http.post(
      Uri.parse('$baseUrl/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
      }),
    );
    return response;
  }

  static Future<http.Response> verifyOTP({
    required String otp,
    required String token,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/verify-login-otp'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'otp': otp,
        'token': token,
      }),
    );
    return response;
  }

  static Future<Map<String, dynamic>> resendOTP({required String email}) async {
    final response = await http.post(
      Uri.parse('$baseUrl/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
      }),
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      return {
        'success': false,
        'message': 'Failed to resend OTP. Please try again.',
      };
    }
  }
}
