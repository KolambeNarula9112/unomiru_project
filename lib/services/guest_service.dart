import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:unomiru/models/guest_model.dart';
import 'package:http/http.dart' as http;

class GuestApiService {
  static String baseUrl = 'https://services.unomiru.com/api';

  static Future<List<Guest>> fetchProperties() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/guest-vr-discover-listing'),
        headers: {
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseBody = json.decode(response.body);
        final List<dynamic> properties = responseBody['properties'];
        return properties.map((item) => Guest.fromJson(item)).toList();
      } else {
        debugPrint('Failed to load properties. Status code: ${response.statusCode}');
        debugPrint('Response body: ${response.body}');
        throw Exception('Failed to load properties');
      }
    } catch (e) {
      debugPrint('Error occurred: $e');
      throw Exception('Error occurred: $e');
    }
  }
}