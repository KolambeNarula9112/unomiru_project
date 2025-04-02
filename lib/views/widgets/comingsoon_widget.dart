import 'package:flutter/material.dart';
import 'package:unomiru/config/colors.dart';

void showComingSoonDialog(BuildContext context) {
  showDialog(
    context: context,
    barrierDismissible:
        false, // Allows dismissal only by pressing the close button
    builder: (BuildContext context) {
      return Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.0),
        ),
        child: Container(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.hourglass_empty,
                size: 50,
                color: Colors.grey,
              ),
              const SizedBox(height: 20),
              const Text(
                'Coming Soon!',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'This feature is under development and will be available soon.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                style: ButtonStyle(
                  foregroundColor: WidgetStateProperty.all<Color>(
                    CustomColors.blackColor.withOpacity(0.7),
                  ),
                  side: WidgetStateProperty.all<BorderSide>(
                    const BorderSide(color: CustomColors.goldenColor, width: 2),
                  ),
                ),
                child: const Text(
                  'Close',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              )

              // ElevatedButton(
              //   onPressed: () {
              //     Navigator.of(context).pop();
              //   },
              //   style: ButtonStyle(
              //     foregroundColor: WidgetStatePropertyAll<Color>(
              //         CustomColors.blackColor.withOpacity(0.7)),
              //   ),
              //   child: const Text(
              //     'Close',
              //     style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              //   ),
              // )
            ],
          ),
        ),
      );
    },
  );
}
