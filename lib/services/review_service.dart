import 'dart:convert';
import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;
import 'package:http/http.dart';
import '../config/constants.dart';
import '../models/review_model.dart';

class ReviewService {
  static Future<ReviewResponse> fetchReviews(int propertyId) async {
    try {
      final response = await http.get(
        Uri.parse('https://services.unomiru.com/api/vr-reviews/$propertyId'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${await Constants.getToken()}',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseBody = json.decode(response.body);
        return ReviewResponse.fromJson(responseBody);
      } else if (response.statusCode == 404) {
        throw Exception('404');
      } else {
        debugPrint(
            'Failed to load reviews. Status code: ${response.statusCode}');
        debugPrint('Response body: ${response.body}');
        throw Exception('Failed to load reviews');
      }
    } catch (e) {
      debugPrint('Error occurred: $e');
      throw Exception('Error occurred: $e');
    }
  }

  static Future<void> submitReview(
      int propertyId, int rating, String reviewText) async {
    try {
      debugPrint('Submitting review for Property ID: $propertyId');

      final request = MultipartRequest(
        'POST',
        Uri.parse('https://services.unomiru.com/api/vr-review/$propertyId'),
      );

      request.headers['Authorization'] = 'Bearer ${await Constants.getToken()}';

      request.fields['Rating'] = rating.toString();
      request.fields['ReviewText'] = reviewText;

      final streamedResponse = await request.send();

      final response = await Response.fromStream(streamedResponse);

      // Check if response status is 200 or 201
      if (response.statusCode == 200 || response.statusCode == 201) {
        debugPrint(
            'Review submitted successfully for Property ID: $propertyId');
      } else {
        debugPrint(
            'Failed to submit review. Status code: ${response.statusCode}');
        debugPrint('Response body: ${response.body}');
        throw Exception('Failed to submit review');
      }
    } catch (e) {
      debugPrint('Error occurred: $e');
      throw Exception('Error occurred: $e');
    }
  }
}
