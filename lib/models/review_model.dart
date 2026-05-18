class ReviewModel {
  final String? id;
  final String userId;
  final String carId;
  final String bookingId;
  final int rating;
  final String comment;
  final String? userName;
  final DateTime? createdAt;

  ReviewModel({
    this.id,
    required this.userId,
    required this.carId,
    required this.bookingId,
    required this.rating,
    required this.comment,
    this.userName,
    this.createdAt,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      id: json['_id'] as String?,
      userId: json['userId'] is Map ? (json['userId']['_id'] ?? '') : (json['userId'] as String? ?? ''),
      carId: json['carId'] is Map ? (json['carId']['_id'] ?? '') : (json['carId'] as String? ?? ''),
      bookingId: json['bookingId'] as String? ?? '',
      rating: json['rating'] as int? ?? 5,
      comment: json['comment'] as String? ?? '',
      userName: json['userId'] is Map ? json['userId']['name'] : null,
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'bookingId': bookingId,
      'rating': rating,
      'comment': comment,
    };
  }
}
