import 'package:flutter/material.dart';

class Review {
  final String id;
  final String businessId;
  final String businessName;
  final String authorId;
  final String authorName;
  final int rating;
  final String title;
  final String content;
  final String sentiment;
  final double sentimentScore;
  final int helpful;
  final int unhelpful;
  final bool verified;
  final DateTime createdAt;

  Review({
    required this.id,
    required this.businessId,
    required this.businessName,
    required this.authorId,
    required this.authorName,
    required this.rating,
    required this.title,
    required this.content,
    required this.sentiment,
    this.sentimentScore = 0.0,
    this.helpful = 0,
    this.unhelpful = 0,
    this.verified = false,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: json['_id'] ?? json['id'] ?? '',
      businessId: json['business'] ?? json['businessId'] ?? '',
      businessName: json['business'] is Map
          ? (json['business']['name'] ?? '')
          : (json['businessName'] ?? ''),
      authorId: json['author'] is Map
          ? (json['author']['_id'] ?? '')
          : (json['author'] ?? json['authorId'] ?? ''),
      authorName: json['author'] is Map
          ? (json['author']['name'] ?? '')
          : (json['authorName'] ?? ''),
      rating: json['rating'] ?? 0,
      title: json['title'] ?? '',
      content: json['content'] ?? '',
      sentiment: json['sentiment'] ?? 'neutral',
      sentimentScore: (json['sentimentScore'] ?? 0).toDouble(),
      helpful: json['helpful'] ?? 0,
      unhelpful: json['unhelpful'] ?? 0,
      verified: json['verified'] ?? false,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'businessId': businessId,
      'businessName': businessName,
      'authorId': authorId,
      'authorName': authorName,
      'rating': rating,
      'title': title,
      'content': content,
      'sentiment': sentiment,
      'sentimentScore': sentimentScore,
      'helpful': helpful,
      'unhelpful': unhelpful,
      'verified': verified,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  String get formattedDate {
    final now = DateTime.now();
    final difference = now.difference(createdAt);

    if (difference.inDays > 30) {
      return '${createdAt.day}/${createdAt.month}/${createdAt.year}';
    } else if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Now';
    }
  }

  Color get sentimentColor {
    switch (sentiment.toLowerCase()) {
      case 'positive':
        return Color(0xFF4CAF50);
      case 'negative':
        return Color(0xFFF44336);
      default:
        return Color(0xFFFFC107);
    }
  }
}
