import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:unomiru/config/colors.dart';

class CustomSystemUI {
  static void defaultUI() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: CustomColors.backgroundColor,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );
  }

  static void transparentUI() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge, overlays: [
      SystemUiOverlay.top,
      SystemUiOverlay.bottom,
    ]);
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        systemNavigationBarColor: Colors.black12,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
    );
  }
}
