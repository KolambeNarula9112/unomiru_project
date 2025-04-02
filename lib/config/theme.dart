import 'package:flutter/material.dart';
import 'package:unomiru/config/colors.dart';

class CustomTheme {
  static ThemeData light() {
    return ThemeData(
      primaryColor: Colors.white,
      scaffoldBackgroundColor: Colors.white,
      fontFamily: 'Montaga',
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: CustomColors.goldenColor,
      ),
      inputDecorationTheme: const InputDecorationTheme(
        floatingLabelStyle: TextStyle(color: CustomColors.goldenColor),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(18.0)),
          borderSide: BorderSide(color: CustomColors.greyColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(18.0)),
          borderSide: BorderSide(color: CustomColors.goldenColor),
        ),
      ),
    );
  }
}
