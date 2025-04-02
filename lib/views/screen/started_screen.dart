import 'package:flutter/material.dart';
import 'package:unomiru/config/colors.dart';
import 'package:unomiru/config/systemui.dart';
import 'package:unomiru/views/screen/auth_screen.dart';
import 'package:unomiru/views/screen/login_screen.dart';

class StartedScreen extends StatelessWidget {
  const StartedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    CustomSystemUI.transparentUI();
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/start-background.png',
              fit: BoxFit.cover,
            ),
          ),
          Center(child: Image.asset('assets/logo.png', height: 160)),
          Positioned(
            bottom: 20,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ElevatedButton(
                      onPressed: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => const AuthScreen()))
                            .then((value) {
                          CustomSystemUI.transparentUI();
                        });
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: CustomColors.goldenColor,
                        foregroundColor: CustomColors.whiteColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text('Get Started',),
                    ),
                    const SizedBox(height: 16),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => const LoginScreen()))
                            .then((value) {
                          CustomSystemUI.transparentUI();
                        });
                      },
                      child: const Text(
                        'Already have an account? Log in',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: CustomColors.whiteColor,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
