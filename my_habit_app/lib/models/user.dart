import 'dart:convert';

class User {
  final int id;
  final String name;
  final String email;
  final int totalPoints;
  final String? profilePictureUrl;
  final String? createdAt;
  final String? updatedAt;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.totalPoints,
    this.profilePictureUrl,
    this.createdAt,
    this.updatedAt,
  });

  /// ✅ Khởi tạo từ JSON Map (từ Laravel API)
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      totalPoints: json['total_points'] ?? 0,
      profilePictureUrl: json['profile_picture_url'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }

  /// ✅ Tạo từ chuỗi JSON (tiện debug)
  factory User.fromJsonString(String jsonStr) {
    final Map<String, dynamic> jsonData = json.decode(jsonStr);
    return User.fromJson(jsonData);
  }

  /// ✅ Chuyển ngược sang JSON Map (để gửi API PUT / PATCH)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'total_points': totalPoints,
      'profile_picture_url': profilePictureUrl,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  /// ✅ Chuyển sang JSON String
  String toJsonString() => json.encode(toJson());
}
