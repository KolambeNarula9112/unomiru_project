import 'dart:convert';
import 'package:http/http.dart' as http;

class SignUpAPIService {
  static String baseUrl = 'https://services.unomiru.com/api';

  static Future<Map<String, dynamic>> signUp({
    required String username,
    required String countryCode,
    required String phoneNumber,
    required String email,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/signup'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'user_name': username,
        'country_code': countryCode,
        'phone_number': phoneNumber,
        'email': email,
      }),
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      return {
        'success': false,
        'message':
            'Email or phone number already exists.\nPlease use a different one.'
      };
    }
  }

  static Future<http.Response> verifyOTP({
    required String otp,
    required String token,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/verify-signup-otp'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'otp': otp,
        'token': token,
      }),
    );
    return response;
  }

  static Future<Map<String, dynamic>> resendOTP({
    required String username,
    required String countryCode,
    required String phoneNumber,
    required String email,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/signup'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'user_name': username,
        'country_code': countryCode,
        'phone_number': phoneNumber,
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
