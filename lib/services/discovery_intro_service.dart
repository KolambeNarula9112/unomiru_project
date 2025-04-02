import 'dart:convert';
import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;

import '../config/constants.dart';
import '../models/discover_intro_model.dart';
class DiscoverIntroApiService {
  static String baseUrl = 'https://services.unomiru.com/api';

  static Future<List<Tag>> fetchTags() async {
    try {
      final token = await Constants.getToken();
      debugPrint('@@@@@@@@@@@@@@@Retrieved token: $token'); 

      final response = await http.get(
        Uri.parse('$baseUrl/all-discover'),
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseBody = json.decode(response.body);
        final List<dynamic> tags = responseBody['tags'];
        return tags.map((item) => Tag.fromJson(item)).toList();
      } else {
        debugPrint('@@@@@@@@@@@@Failed to load tags. Status code: ${response.statusCode}');
        debugPrint('@@@@@@@@@@@@@@@Response body: ${response.body}');
        throw Exception('Failed to load tags');
      }
    } catch (e) {
      debugPrint('@@@@@@@@@Error occurred: $e');
      throw Exception('Error occurred: $e');
    }
  }
 static Future<http.Response> postSelectedTags(List<int> selectedTagIds) async {
    try {
      final token = await Constants.getToken();
      debugPrint('Retrieved token: $token');

      final response = await http.post(
        Uri.parse('$baseUrl/customize-discover'),
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
        body: json.encode({"tags": selectedTagIds}),
      );

      if (response.statusCode == 200) {
        debugPrint('Tags updated successfully.');
      } else {
        debugPrint('Failed to update tags. Status code: ${response.statusCode}');
        debugPrint('Response body: ${response.body}');
        throw Exception('Failed to update tags');
      }
      
      return response;
    } catch (e) {
      debugPrint('Error occurred: $e');
      throw Exception('Error occurred: $e');
    }
  }
}



