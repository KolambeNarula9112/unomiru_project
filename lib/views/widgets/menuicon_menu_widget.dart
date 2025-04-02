import 'package:flutter/material.dart';

class CustomMenuIcon extends StatelessWidget {
  final GlobalKey<ScaffoldState> scaffoldKey;
  final ValueNotifier<Color> colorNotifier;

  const CustomMenuIcon({
    super.key,
    required this.scaffoldKey,
    required this.colorNotifier,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Open the drawer when the menu icon is tapped
        scaffoldKey.currentState?.openDrawer();
      },
      child: ValueListenableBuilder<Color>(
        valueListenable: colorNotifier,
        builder: (context, color, child) {
          return Icon(
            Icons.menu_outlined,
            color: color,
          );
        },
      ),
    );
  }
}
