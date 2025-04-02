import 'dart:convert';
import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;
import 'package:unomiru/models/opportunity_model.dart';

import '../config/constants.dart';
import '../models/property_model.dart';

class SearchApiService {
  static String baseUrl = 'https://services.unomiru.com/api';

  static Future<List<Property>> searchProperties(String query) async {
    try {
      // final token = await Constants.getToken();
      // debugPrint('Retrieved token: $token');
      final response = await http.post(
        Uri.parse('$baseUrl/vr360/search'),
        headers: {
          'Content-Type': 'application/json',
          //   if (token != null) 'Authorization': 'Bearer $token',
        },
        body: json.encode({"search_input": query}),
      );

      debugPrint('Response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        debugPrint('Response body: ${response.body}');

        final Map<String, dynamic> responseBody = json.decode(response.body);
        debugPrint('Parsed data: ${responseBody['properties']}');

        final List<dynamic> properties = responseBody['properties'];
        return properties.map((item) => Property.fromJson(item)).toList();
      } else {
        debugPrint('Failed to search properties: ${response.body}');
        throw Exception('Failed to search properties');
      }
    } catch (e) {
      debugPrint('Error occurred: $e');
      throw Exception('Error occurred: $e');
    }
  }
}

class SearchApiOpportunityService {
  static String baseUrl = 'https://services.unomiru.com/api';

  static Future<List<OpportunityModel>> searchPropertyOpportunity(String query) async {
    try {
      final token = await Constants.getToken();
      debugPrint('Retrieved token: $token');

      final response = await http.post(
        Uri.parse('$baseUrl/property/search'),
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
        body: json.encode({"search_input": query}),
      );

      debugPrint('Response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        debugPrint('Response body: ${response.body}');

        final Map<String, dynamic> responseBody = json.decode(response.body);

        debugPrint('Parsed data: ${responseBody['properties']}');

        final List<dynamic> properties = responseBody['properties'];

        return properties
            .map((item) => OpportunityModel.fromJson(item))
            .toList();
      } else {
        debugPrint('Failed to search properties: ${response.body}');
        throw Exception('Failed to search properties');
      }
    } catch (e) {
      debugPrint('Error occurred: $e');
      throw Exception('Error occurred: $e');
    }
  }
}
