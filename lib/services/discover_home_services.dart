import 'dart:convert';
import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;
import 'package:unomiru/config/constants.dart';
import 'package:unomiru/models/property_model.dart';

class DiscoverApiService {
  static String baseUrl = 'https://services.unomiru.com/api';

  static Future<List<Property>> fetchDiscoverListings() async {
    try {
      final token = await Constants.getToken();
      debugPrint('Retrieved token: $token');

      final response = await http.get(
        Uri.parse('$baseUrl/vr-discover-listing'),
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
      );

      debugPrint('Response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        debugPrint('Response body: ${response.body}');

        final Map<String, dynamic> responseBody = json.decode(response.body);

        debugPrint('Parsed data: ${responseBody['properties']}');

        final List<dynamic> properties = responseBody['properties'];

        return properties.map((item) => Property.fromJson(item)).toList();
      } else {
        debugPrint('Failed to load listings: ${response.body}');
        throw Exception('Failed to load listings');
      }
    } catch (e) {
      debugPrint('Error occurred: $e');
      throw Exception('Error occurred: $e');
    }
  }
}
