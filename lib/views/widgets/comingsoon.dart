// coming_soon_page.dart
import 'package:flutter/material.dart';

class ComingSoonPage extends StatelessWidget {
  const ComingSoonPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      // appBar: AppBar(
      //   title: Text('Coming Soon'),
      // ),
      body: Center(
        child: Text(
          'This feature is coming soon!',
          style: TextStyle(fontSize: 24),
        ),
      ),
    );
  }
}
