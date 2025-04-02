import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:unomiru/config/systemui.dart';
import 'package:unomiru/config/theme.dart';
import 'package:unomiru/views/screen/splash_screen.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    CustomSystemUI.defaultUI();
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarBrightness: Brightness.light,
        statusBarIconBrightness: Brightness.dark,
        systemStatusBarContrastEnforced: false,
      ),
    );
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: CustomTheme.light(),
      builder: (context, child) {
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: const SystemUiOverlayStyle(
            statusBarColor: Color(0xFFF8F3ED),
            statusBarBrightness: Brightness.light,
            statusBarIconBrightness: Brightness.dark,
            systemStatusBarContrastEnforced: false,
          ),
          child: child!,
        );
      },
      home: const SplashScreen(),
    );
  }
}