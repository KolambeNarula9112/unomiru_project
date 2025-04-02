import 'package:flutter/material.dart';
import 'package:unomiru/views/widgets/review.dart';
import '../../config/colors.dart';
import '../../services/review_service.dart';
import '../../models/review_model.dart';
import '../widgets/guidelines_widget.dart';

class ReviewPage extends StatefulWidget {
  final int propertyId;

  const ReviewPage({super.key, required this.propertyId});

  @override
  ReviewPageState createState() => ReviewPageState();
}

class ReviewPageState extends State<ReviewPage> {
  late Future<ReviewResponse> _reviewsFuture;

  @override
  void initState() {
    super.initState();
    _reviewsFuture = ReviewService.fetchReviews(widget.propertyId);
  }

  void _refreshReviews(int rating, String reviewText) {
    setState(() {
      // Fetch the reviews again after the new review is added
      _reviewsFuture = ReviewService.fetchReviews(widget.propertyId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CustomColors.background,
      appBar: AppBar(
        backgroundColor: CustomColors.background,
        automaticallyImplyLeading: false,
        title: Padding(
          padding: const EdgeInsets.only(left: 15.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () {
                  Navigator.of(context).pop();
                },
                child: const Icon(
                  Icons.arrow_back_ios_new,
                ),
              ),
              const SizedBox(width: 10),
              Image.asset(
                'assets/app_logo.png',
                height: 35,
                width: 40,
              ),
            ],
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.only(left: 30, top: 5, right: 20),
        child: FutureBuilder<ReviewResponse>(
          future: _reviewsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              // Check if the error is a 404
              if (snapshot.error.toString().contains('404')) {
                // Return 0 reviews if it's a 404 error
                return _buildReviewsSection(0, []);
              }
              return Center(child: Text('Error: ${snapshot.error}'));
            } else if (snapshot.hasData) {
              final reviews = snapshot.data!.reviews;
              double averageRating = 0.0;
              if (reviews.isNotEmpty) {
                averageRating =
                    reviews.map((r) => r.rating).reduce((a, b) => a + b) /
                        reviews.length;
              }

              final ratingCounts = List<int>.filled(5, 0);
              for (var review in reviews) {
                ratingCounts[review.rating - 1]++;
              }

              return _buildReviewsSection(
                  reviews.length, reviews, averageRating, ratingCounts);
            } else {
              return const Center(child: Text('No reviews available'));
            }
          },
        ),
      ),
    );
  }

  Widget _buildReviewsSection(int reviewCount, List<Review> reviews,
      [double averageRating = 0.0, List<int>? ratingCounts]) {
    double maxRating = 5.0;
    double percentageRating = (averageRating / maxRating) * 100;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 5),
            Align(
              alignment: Alignment.center,
              child: Text(
                "Ratings and Reviews ($reviewCount)",
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        const Align(
          alignment: Alignment.center,
          child: Text(
            "Summary",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
        const SizedBox(height: 25),
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: List.generate(
                  5,
                  (i) => _buildRatingBar((5 - i).toDouble(),
                      ratingCounts?[4 - i] ?? 0, reviewCount)),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      averageRating.toStringAsFixed(1),
                      style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                          color: CustomColors.blackColor),
                    ),
                    const SizedBox(width: 5),
                    const Icon(Icons.star, color: CustomColors.averageRating)
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  "$reviewCount Reviews",
                  style: TextStyle(
                      fontSize: 15,
                      color: CustomColors.blackColor.withOpacity(0.7),
                      fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 5),
                Text(
                  "${percentageRating.toStringAsFixed(1)}%",
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: CustomColors.blackColor,
                  ),
                ),
                Text(
                  "Recommnedation",
                  style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: CustomColors.blackColor.withOpacity(0.7)),
                )
              ],
            ),
          ],
        ),
        const SizedBox(height: 20),
        Center(
          child: Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 32.0, vertical: 12.0),
            child: GestureDetector(
              onTap: () {
                _showReviewDialog(context);
              },
              child: const Text(
                "Write a Review",
                style: TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 18,
                    color: CustomColors.blackColor),
              ),
            ),
          ),
        ),
        GestureDetector(
          onTap: () {
            showGuidelinesDialog(context);
          },
          child: RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text:
                      "Reviews are managed by a third party to verify authenticity\n",
                  style: TextStyle(
                      color: CustomColors.blackColor.withOpacity(0.5),
                      fontSize: 12,
                      fontFamily: "Montaga"),
                ),
                TextSpan(
                  text: "and compliance with our ",
                  style: TextStyle(
                      color: CustomColors.blackColor.withOpacity(0.5),
                      fontSize: 12,
                      fontFamily: "Montaga"),
                ),
                const TextSpan(
                  text: "Ratings & Reviews Guidelines",
                  style: TextStyle(
                    color: CustomColors.reviewColor,
                    fontSize: 12,
                    fontFamily: "Montaga",
                    decoration: TextDecoration.underline,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Expanded(
          child: ListView.builder(
            itemCount: reviewCount,
            itemBuilder: (context, index) {
              final review = reviews[index];
              return Column(
                children: [
                  _buildReviewTile(review),
                  const SizedBox(height: 10)
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildRatingBar(double rating, int count, int total) {
    final barWidth = total == 0 ? 0.0 : (count / total) * 200;
    return Row(
      children: [
        Text("${rating.toInt()} "),
        const SizedBox(width: 5),
        Stack(
          children: [
            Container(
              width: 200,
              height: 10,
              color: Colors.grey[300],
            ),
            Container(
              width: barWidth,
              height: 10,
              color: Colors.amber,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildReviewTile(Review review) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              review.username ?? "Anonymous",
              style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 15,
                  color: CustomColors.blackColor),
            ),
            const SizedBox(width: 5),
            const SizedBox(width: 30),
            Transform.translate(
              offset: const Offset(70, 10),
              child: Row(
                children: List.generate(5, (index) {
                  return Icon(
                    Icons.star,
                    color: index < review.rating
                        ? CustomColors.averageRating
                        : Colors.grey,
                    size: 24,
                  );
                }),
              ),
            ),
          ],
        ),
        // SizedBox(height: 5),
        const Text(
          "Verified Buyer",
          style: TextStyle(
              color: Colors.green, fontSize: 12, fontWeight: FontWeight.w400),
        ),
        const SizedBox(height: 10),
        Text(
          review.reviewText,
          style: const TextStyle(
              fontWeight: FontWeight.w400,
              fontSize: 12,
              color: CustomColors.blackColor),
        ),
        // SizedBox(height: 5),
        // Text(
        //   review.reviewText,
        //   style: TextStyle(
        //       fontWeight: FontWeight.w400,
        //       fontSize: 11,
        //       color: CustomColors.blackColor.withOpacity(0.6)),
        // ),
        const SizedBox(height: 10),
        // Divider(endIndent: 50,)
        // Row(
        //   children: [
        //     for (int i = 0; i < 3; i++)
        //       Container(
        //         width: 50,
        //         height: 50,
        //         decoration: BoxDecoration(
        //           borderRadius: BorderRadius.circular(8),
        //           color: Colors.grey[300],
        //         ),
        //         child: Center(
        //           child: Text("+10", style: TextStyle(color: Colors.black)),
        //         ),
        //       ),
        //   ],
        // ),
      ],
    );
  }

  void _showReviewDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return ReviewDialog(
          onSubmit: (rating, reviewText) {
            _refreshReviews(
              rating,
              reviewText,
            );
          },
          propertyId: widget.propertyId,
        );
      },
    );
  }
}
