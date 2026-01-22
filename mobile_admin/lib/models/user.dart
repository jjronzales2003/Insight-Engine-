class User {
  final String id;
  final String name;
  final String email;
  final String role;
  final String? phone;
  final String? location;
  final String? businessName;
  final String? businessType;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.phone,
    this.location,
    this.businessName,
    this.businessType,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? json['_id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? 'resident',
      phone: json['phone'],
      location: json['location'],
      businessName: json['businessName'],
      businessType: json['businessType'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role,
      'phone': phone,
      'location': location,
      'businessName': businessName,
      'businessType': businessType,
    };
  }
}
