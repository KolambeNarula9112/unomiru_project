import 'dart:convert';
import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;
import 'package:http/http.dart';
import 'package:intl/intl.dart';
import 'package:unomiru/config/constants.dart';
import 'package:unomiru/models/opportunity_model.dart';
import 'package:unomiru/models/review_model.dart';

class OpportunityAPIService {
  static const String baseUrl = 'https://services.unomiru.com/api';

  static Future<List<OpportunityModel>> getOpportunities() async {
    try {
      String? token = await Constants.getToken();
      if (token == null || token.isEmpty) {
        throw Exception('Token is null or empty');
      }

      final response = await http.get(
        Uri.parse('$baseUrl/properties'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> propertiesJson = data['properties'] ?? [];
        return propertiesJson
            .map((json) => OpportunityModel.fromJson(json))
            .toList();
      } else {
        throw Exception('Failed to load opportunities: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching opportunities: $e');
    }
  }

  static const String _baseUrl =
      'https://services.unomiru.com/api/user/properties';

  static Future<List<OpportunityModel>> fetchProperties() async {
    debugPrint('Base URL: $_baseUrl');

    String? token = await Constants.getToken();
    final response = await http.get(
      Uri.parse(_baseUrl),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    // Log the response for debugging
    debugPrint('Response status: ${response.statusCode}');
    debugPrint('Response body: ${response.body}');

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);
      final List<dynamic> propertiesJson = data['properties'];
      return propertiesJson
          .map((json) => OpportunityModel.fromJson(json))
          .toList();
    } else {
      throw Exception(
          'Failed to load properties: ${response.statusCode} - ${response.body}');
    }
  }

  static Future<MultipartRequest> ocrOpportunity(
      {required String cardImageBase64}) async {
    final token = await Constants.getToken();
    if (token == null) throw 'Token not found';
    var request = http.MultipartRequest('POST', Uri.parse('$baseUrl/extract'));

    request.headers['Authorization'] = 'Bearer $token';
    request.headers['Content-Type'] = 'multipart/form-data';

    if (cardImageBase64.isNotEmpty) {
      final imageBytes = base64Decode(cardImageBase64);
      request.files.add(http.MultipartFile.fromBytes('image', imageBytes,
          filename: 'image.jpg'));
    }

    return request;
  }

  static Future<http.MultipartRequest> submitOpportunity({
    required String pname,
    required String pemail,
    required String address,
    required String latitude,
    required String longitude,
    required String designation,
    required String companyName,
    required String mobileNumber,
    required String selfieImageBase64,
    required String propertyImageBase64,
    required String visitingImageBase64,
    required DateTime clickeAt,
  }) async {
    final token = await Constants.getToken();
    var request = http.MultipartRequest('POST', Uri.parse('$baseUrl/property'))
      ..headers['Authorization'] = 'Bearer $token'
      ..headers['Content-Type'] = 'multipart/form-data'
      ..fields.addAll({
        'PName': pname,
        'Address': address,
        'Latitude': latitude,
        'Longitude': longitude,
        'Designation': designation,
        'CompanyName': companyName,
        'MobileNumber': mobileNumber,
        "PEmail": pemail,
        "ClickDateTime": DateFormat('yyyy-MM-dd HH:mm:ss').format(clickeAt),
      });

    request.files.add(
      http.MultipartFile.fromBytes(
          'VisitingCardURL', base64Decode(visitingImageBase64),
          filename: 'VisitingCardURL.jpg'),
    );
    request.files.add(
      http.MultipartFile.fromBytes(
          'SelfieWithPropertyURL', base64Decode(selfieImageBase64),
          filename: 'SelfieWithPropertyURL.jpg'),
    );
    request.files.add(
      http.MultipartFile.fromBytes(
          'PropertyImageURL', base64Decode(propertyImageBase64),
          filename: 'PropertyImageURL.jpg'),
    );
    return request;
  }

  static Future<http.MultipartRequest> updateOpportunity({
    required int propertyId,
    required String pname,
    required String pemail,
    required String address,
    required String latitude,
    required String longitude,
    required String designation,
    required String companyName,
    required String mobileNumber,
    required String selfieImageBase64,
    required String propertyImageBase64,
    required String visitingImageBase64,
    required DateTime? clickeAt,
  }) async {
    final token = await Constants.getToken();
    var request =
        http.MultipartRequest('PUT', Uri.parse('$baseUrl/property/$propertyId'))
          ..headers['Authorization'] = 'Bearer $token'
          ..headers['Content-Type'] = 'multipart/form-data'
          ..fields.addAll({
            'PName': pname,
            'Address': address,
            'Latitude': latitude,
            'Longitude': longitude,
            'Designation': designation,
            'CompanyName': companyName,
            'MobileNumber': mobileNumber,
            "PEmail": pemail,
          });

    if (clickeAt != null) {
      request.fields.addAll({
        "ClickDateTime": DateFormat('yyyy-MM-dd HH:mm:ss').format(clickeAt),
      });
    }

    request.files.add(
      http.MultipartFile.fromBytes(
          'VisitingCardURL', base64Decode(visitingImageBase64),
          filename: 'VisitingCardURL.jpg'),
    );
    request.files.add(
      http.MultipartFile.fromBytes(
          'SelfieWithPropertyURL', base64Decode(selfieImageBase64),
          filename: 'SelfieWithPropertyURL.jpg'),
    );
    request.files.add(
      http.MultipartFile.fromBytes(
          'PropertyImageURL', base64Decode(propertyImageBase64),
          filename: 'PropertyImageURL.jpg'),
    );
    return request;
  }

  static Future<OpportunityModel?> getOpportunityById(int propertyId) async {
    try {
      final token = await Constants.getToken();

      final response = await http.get(
        Uri.parse('$baseUrl/property/$propertyId'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      debugPrint('Response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return OpportunityModel.fromJson(data['property']);
      } else {
        debugPrint('Failed to load property: ${response.statusCode}');
        throw Exception('Failed to load property: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error: $e');
      throw Exception('Error fetching property: $e');
    }
  }

  static Future<bool> submitComment(
      int propertyId, int rating, String reviewText) async {
    try {
      // Retrieve the token
      String? token = await Constants.getToken();
      if (token == null) {
        debugPrint('No token found. Cannot submit comment.');
        return false; // Handle the case where there is no token
      }

      final response = await http.post(
        Uri.parse('$baseUrl/property/review/$propertyId'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token', // Use the retrieved token
        },
        body: jsonEncode({
          'Rating': rating,
          'ReviewText': reviewText,
        }),
      );

      if (response.statusCode == 201) {
        final responseData = jsonDecode(response.body);
        debugPrint(responseData['message']); // Handle success
        return true; // Indicate success
      } else {
        debugPrint('Failed to submit comment: ${response.statusCode}');
        return false; // Indicate failure
      }
    } catch (e) {
      debugPrint('Error submitting comment: $e');
      return false; // Indicate failure
    }
  }

  static Future<List<Review>> fetchReviews(int propertyId) async {
    // Retrieve the token from SharedPreferences
    final token = await Constants.getToken();
    debugPrint('Retrieved token: $token'); // debugPrint the retrieved token

    final response = await http.get(
      Uri.parse(
          'https://services.unomiru.com/api/property/reviews/$propertyId'),
      headers: {
        'Authorization': 'Bearer $token', // Include token in headers
      },
    );

    debugPrint(
        'Response status for reviews: ${response.statusCode}'); // Log response status

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      debugPrint('Response data for reviews: $data'); // Log response data

      if (data['status'] == 200) {
        List<Review> reviews = (data['Reviews'] as List)
            .map((review) => Review.fromJson(review))
            .toList();
        debugPrint(
            'Fetched ${reviews.length} reviews'); // Log number of reviews fetched
        return reviews;
      } else {
        // Handle case where status is not 200
        throw Exception('Failed to load reviews: ${data['message']}');
      }
    } else if (response.statusCode == 404) {
      // Return an empty list instead of throwing an error
      debugPrint('No reviews found for property ID: $propertyId');
      return []; // Return an empty list to indicate no reviews
    } else {
      throw Exception('Failed to load reviews: ${response.statusCode}');
    }
  }
}
