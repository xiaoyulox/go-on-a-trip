// Tencent Copilot License Header (Apache 2.0)
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.

/// A user's guide / rating for a scenic spot.
class Review {
  final int id;
  final int placeId;
  final String userName;
  final int rating;
  final String content;
  final String createdAt;

  const Review({
    required this.id,
    required this.placeId,
    required this.userName,
    required this.rating,
    required this.content,
    required this.createdAt,
  });

  factory Review.fromJson(Map<String, dynamic> json) => Review(
        id: json['id'] as int,
        placeId: json['place_id'] as int,
        userName: json['user_name'] as String? ?? '匿名游客',
        rating: json['rating'] as int? ?? 0,
        content: json['content'] as String? ?? '',
        createdAt: json['created_at'] as String? ?? '',
      );
}

/// Review list payload: reviews + aggregate stats.
class ReviewSummary {
  final List<Review> reviews;
  final double average;
  final int count;

  const ReviewSummary({
    required this.reviews,
    required this.average,
    required this.count,
  });
}