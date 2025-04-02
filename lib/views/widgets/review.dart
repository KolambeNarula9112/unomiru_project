import 'package:flutter/material.dart';
import 'package:unomiru/config/colors.dart';
import 'package:unomiru/services/review_service.dart';

class ReviewDialog extends StatefulWidget {
  final Function(int rating, String reviewText) onSubmit;
  final int propertyId;

  const ReviewDialog({
    super.key,
    required this.onSubmit,
    required this.propertyId,
  });

  @override
  ReviewDialogState createState() => ReviewDialogState();
}

class ReviewDialogState extends State<ReviewDialog> {
  int _rating = 0;
  final TextEditingController _reviewController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      contentPadding: const EdgeInsets.only(left: 20, right: 20),
      backgroundColor: CustomColors.background,
      title: const Center(child: Text("Write a Review")),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (index) {
              return IconButton(
                padding: EdgeInsets.zero,
                icon: Icon(
                  index < _rating ? Icons.star : Icons.star_border,
                  color: Colors.amber,
                  size: 20.0, // Set the desired size for the stars here
                ),
                onPressed: () {
                  setState(() {
                    _rating = index + 1;
                  });
                },
              );
            }),
          ),
          TextField(
            controller: _reviewController,
            decoration: const InputDecoration(labelText: "Review"),
            maxLines: 3,
          ),
          const SizedBox(height: 10),
        ],
      ),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        ElevatedButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: CustomColors.goldenColor,
          ),
          child: const Text(
            'Cancel',
            style: TextStyle(color: CustomColors.fontColor, fontSize: 14),
          ),
        ),
        ElevatedButton(
          onPressed: () async {
            final reviewText = _reviewController.text;
            try {
              // Use the propertyId passed to the dialog
              await ReviewService.submitReview(widget.propertyId, _rating, reviewText);

              // Refresh reviews on the ReviewPage by calling the onSubmit callback
              widget.onSubmit(_rating, reviewText);

              Navigator.pop(context); // Close the dialog
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Review submitted successfully!")),
              );
            } catch (e) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Already Submitted.")),
              );
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: CustomColors.goldenColor,
          ),
          child: const Text(
            'Submit',
            style: TextStyle(color: CustomColors.fontColor, fontSize: 14),
          ),
        ),
      ],
    );
  }
}

