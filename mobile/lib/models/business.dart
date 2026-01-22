class Business {
  final String id;
  final String name;
  final String type;
  final String description;
  final String location;
  final String municipality;
  final double averageRating;
  final int totalReviews;
  final String? contact;
  final String? email;
  final String? website;
  final String? imageUrl;
  final bool verified;
  final DateTime createdAt;

  Business({
    required this.id,
    required this.name,
    required this.type,
    required this.location,
    required this.municipality,
    required this.averageRating,
    required this.totalReviews,
    this.description = '',
    this.contact,
    this.email,
    this.website,
    this.imageUrl,
    this.verified = false,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory Business.fromJson(Map<String, dynamic> json) {
    return Business(
      id: json['_id'] ?? json['id'] ?? '',
      name: json['name'] ?? '',
      type: json['type'] ?? '',
      description: json['description'] ?? '',
      location: json['location'] ?? '',
      municipality: json['municipality'] ?? '',
      averageRating: (json['averageRating'] ?? 0).toDouble(),
      totalReviews: json['totalReviews'] ?? 0,
      contact: json['contact'],
      email: json['email'],
      website: json['website'],
      imageUrl: json['image'],
      verified: json['verified'] ?? false,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'description': description,
      'location': location,
      'municipality': municipality,
      'averageRating': averageRating,
      'totalReviews': totalReviews,
      'contact': contact,
      'email': email,
      'website': website,
      'image': imageUrl,
      'verified': verified,
    };
  }

  String get ratingDisplay => averageRating.toStringAsFixed(1);
}
