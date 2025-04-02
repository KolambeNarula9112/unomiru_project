import 'package:flutter/material.dart';
import 'package:unomiru/config/colors.dart';
import 'package:unomiru/services/opportunity_api_services.dart';

Future<void> showCommentDialog(BuildContext context, int propertyId) {
  final TextEditingController reviewController = TextEditingController();
  int rating = 0;

  return showDialog<void>(
    barrierDismissible: false,
    context: context,
    builder: (context) {
      return AlertDialog(
        backgroundColor: CustomColors.background,
        title: const Center(child: Text('Submit Comment')),
        content: StatefulBuilder(
          builder: (context, setState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Star rating selection
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (index) {
                    return IconButton(
                      icon: Icon(
                        index < rating ? Icons.star : Icons.star_border,
                        color: Colors.amber,
                      ),
                      onPressed: () {
                        setState(() {
                          rating = index + 1;
                        });
                      },
                    );
                  }),
                ),
                const SizedBox(height: 16.0),
                TextField(
                  controller: reviewController,
                  decoration: const InputDecoration(
                    labelText: 'Write your comment',
                  ),
                ),
              ],
            );
          },
        ),
        actions: [
          ElevatedButton(
            onPressed: () async {
              if (reviewController.text.isNotEmpty && rating > 0) {
                try {
                  // Call the API to submit the comment
                  bool success = await OpportunityAPIService.submitComment(
                    propertyId,
                    rating,
                    reviewController.text,
                  );

                  // Print the status code for debugging
                  print("Submit comment success: $success");

                  Navigator.of(context).pop();

                  if (success) {
                    Navigator.of(context).pop(true);
                  } else {
                    // Show custom dialog if already submitted
                    showDialog(
                      context: context,
                      barrierDismissible: false,
                      builder: (BuildContext context) {
                        return AlertDialog(
                          backgroundColor: CustomColors.background,
                          title: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Center(
                                child: Text(
                                  'Review Already Submitted',
                                  style: TextStyle(fontSize: 16),
                                ),
                              ),
                            ],
                          ),
                          content: const Padding(
                            padding: EdgeInsets.all(8.0),
                            child: Text(
                              textAlign: TextAlign.center,
                              'You have already submitted a review for this property.',
                              style: TextStyle(color: Colors.black),
                            ),
                          ),
                          actions: [
                            Center(
                              child: TextButton(
                                style: TextButton.styleFrom(
                                  backgroundColor: CustomColors.goldenColor,

                                ),
                                onPressed: () {
                                  Navigator.of(context)
                                      .pop(); 
                                  Navigator.of(context).pop();
                                },
                                child: const Text(
                                  'Close',
                                  style: TextStyle(color: Colors.white),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    );
                  }
                } catch (error) {
                  // Handle any errors
                  print("Error submitting comment: $error");
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('An error occurred. Please try again.'),
                    ),
                  );
                }
              } else {
                // Show an error if the fields are empty
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Please enter a comment and rating'),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: CustomColors.goldenColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Center(
                child: Text('Submit', style: TextStyle(color: Colors.white))),
          ),
        ],
      );
    },
  );
}
