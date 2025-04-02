import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:unomiru/config/colors.dart';
import 'package:unomiru/services/storage_services.dart';
import 'package:unomiru/views/screen/started_screen.dart';

import '../widgets/bottombar_widget.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  late VideoPlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.asset('assets/uno.mp4')
      ..initialize().then((_) {
        setState(() {});
      })
      ..play();
    _controller.setLooping(true);
    navigateToStartScreen();
  }

  void navigateToStartScreen() {
    Future.delayed(const Duration(seconds: 8), () async {
      try {
        if (mounted == false) throw Exception('Mounted Error');
        final isUserLoggedIn = await StorageServices.isUserLoggedIn();
        if (isUserLoggedIn) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const BottomBar()),
          );
        } else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const StartedScreen()),
          );
        }
      } catch (e) {
        navigateToStartScreen();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CustomColors.whiteColor,
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: _controller.value.isInitialized
                  ? AspectRatio(
                      aspectRatio: _controller.value.aspectRatio,
                      child: VideoPlayer(_controller),
                    )
                  : Container(
                      color: CustomColors.whiteColor,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
