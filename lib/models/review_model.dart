class Review {
  final String createdDate;
  final int rating;
  final int? reviewID;
  final String reviewText;
  final int? userID;
  final String? firstName;
  final String? lastName;
  final String? username;

  Review({
    required this.createdDate,
    required this.rating,
    this.reviewID,
    required this.reviewText,
    this.userID,
    this.firstName,
    this.lastName,
    this.username,
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      createdDate: json['CreatedDate'] ?? '',
      rating: json['Rating'] ?? 0,
      reviewID: json['ReviewID'], // Could be null
      reviewText: json['ReviewText'] ?? '',
      userID: json['UserID'], // Could be null
      firstName: json['FirstName'], // Could be null
      lastName: json['LastName'], // Could be null
      username: json['Username'], // Could be null
    );
  }
}

class ReviewResponse {
  final double averageRating;
  final String message;
  final List<Review> reviews;
  final int status;

  ReviewResponse({
    required this.averageRating,
    required this.message,
    required this.reviews,
    required this.status,
  });
  factory ReviewResponse.fromJson(Map<String, dynamic> json) {
    var reviewsList = json['Reviews'] as List;
    List<Review> reviewItems =
        reviewsList.map((i) => Review.fromJson(i)).toList();

    return ReviewResponse(
      averageRating:
          json['AverageRating']?.toDouble() ?? 0.0, // Ensure it's a double
      message: json['message'] ?? '', // Extra field
      reviews: reviewItems,
      status: json['status'] ?? 0,
    );
  }
}
