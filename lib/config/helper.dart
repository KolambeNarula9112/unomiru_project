import 'package:flutter/material.dart';
import 'package:unomiru/config/colors.dart';

class Helper {
  static void snacker(BuildContext context, String message, {Color? color}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.white)),
        backgroundColor: color ?? CustomColors.goldenColor,
      ),
    );
  }

  static int? kPhoneNumberTextFieldMaxLength(String countryCode) {
    Map<String, int> countryCodeToLength = {
      '+1': 10, // Canada & US
      '+33': 9, // France
      '+91': 10, // India
    };
    return countryCodeToLength[countryCode];
  }
}
