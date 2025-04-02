import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:unomiru/config/constants.dart';

class DetailApiService {
  static String baseUrl = 'https://services.unomiru.com/api';

  static Future<Map<String, dynamic>> fetchPropertyDetails(int id) async {
    try {
      // Get the token from SharedPreferences
      String? token = await Constants.getToken();

      final response = await http.get(
        Uri.parse('$baseUrl/vr-discover-listing/$id'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token', // Include the token in the headers
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseBody = json.decode(response.body);
        return responseBody['property'];
      } else {
        debugPrint(
            'Failed to load property. Status code: ${response.statusCode}');
        debugPrint('Response body: ${response.body}');
        throw Exception('Failed to load property');
      }
    } catch (e) {
      debugPrint('Error occurred: $e');
      throw Exception('Error occurred: $e');
    }
  }

  static Future<Map<String, dynamic>> addToWishlist(int userId) async {
    try {
      String? token = await Constants.getToken();

      debugPrint("User ID: $userId");

      final response = await http.post(
        Uri.parse('$baseUrl/wishlist/$userId'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        debugPrint("@@@@@@@@@@@@@@@@@@@@@@@@@@Success");
        return json.decode(response.body);
      } else {
        debugPrint(
            'Failed to add to wishlist. Status code: ${response.statusCode}');
        return {
          'status': response.statusCode,
          'message': 'Failed to add to wishlist'
        };
      }
    } catch (e) {
      debugPrint('Error occurred: $e');
      return {'status': 500, 'message': 'Error occurred: $e'};
    }
  }
}
