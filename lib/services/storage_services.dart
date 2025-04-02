import 'package:flutter/material.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unomiru/models/account_preference_model.dart';

class StorageServices {
  static const _kCountryCodeKey = 'countryCode';
  static const _kPhoneNumberKey = 'phoneNumber';
  static const _kEmailKey = 'email';
  static const _kTokenKey = 'auth_token';
  static const String _usernameKey = 'username';
  static Future<bool> saveUserCredentials(String username, String email) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Save the data
      await prefs.setString(_usernameKey, username);
      await prefs.setString(_kEmailKey, email);

      // Verify the data was saved correctly
      final savedUsername = prefs.getString(_usernameKey);
      final savedEmail = prefs.getString(_kEmailKey);

      // Return true only if both values were saved correctly
      return savedUsername == username && savedEmail == email;
    } catch (e) {
      return false;
    }
  }

  // Method to get username with additional verification
  static Future<String?> getUsername() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final username = prefs.getString(_usernameKey);
      return username;
    } catch (e) {
      debugPrint('Error retrieving username: $e');
      return null;
    }
  }

  // Method to get email with additional verification
  static Future<String?> getEmail() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final email = prefs.getString(_kEmailKey);
      debugPrint('Retrieved email from storage: $email');
      return email;
    } catch (e) {
      debugPrint('Error retrieving email: $e');
      return null;
    }
  }

  static Future<bool> isUserLoggedIn() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final emailID = prefs.getString(_kEmailKey);
    final phoneNumber = prefs.getString(_kPhoneNumberKey);
    final token = prefs.getString(_kTokenKey);
    // Check if token is valid and not expired, assuming a function isTokenValid(token) exists
    return (emailID != null &&
        phoneNumber != null &&
        token != null &&
        await isTokenValid(token));
  }

  static Future<bool> isTokenValid(String token) async {
    // Add your logic here to check if the token is valid
    // For example, you can use JwtDecoder.isExpired(token)
    return !JwtDecoder.isExpired(token);
  }

  static Future<AccountPreferenceModel> getUserData() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final countryCode = prefs.getString(_kCountryCodeKey);
    final phoneNumber = prefs.getString(_kPhoneNumberKey);
    final email = prefs.getString(_kEmailKey);
    return AccountPreferenceModel(
      countryCode: countryCode,
      phoneNumber: phoneNumber,
      email: email,
    );
  }

  static Future<void> setUserData(AccountPreferenceModel accountData) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    if (accountData.countryCode != null) {
      prefs.setString(_kCountryCodeKey, accountData.countryCode!);
    }
    if (accountData.phoneNumber != null) {
      prefs.setString(_kPhoneNumberKey, accountData.phoneNumber!);
    }
    if (accountData.email != null) {
      prefs.setString(_kEmailKey, accountData.email!);
    }
  }

  static Future<void> logOutUser() async => await _clearAccountData();

  static Future<void> _clearAccountData() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kTokenKey);
    prefs.remove(_kCountryCodeKey);
    prefs.remove(_kPhoneNumberKey);
    prefs.remove(_kEmailKey);
  }
}
