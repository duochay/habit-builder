import 'dart:convert';

class Achievement {
  final int id;
  final String title;
  final String? description;
  final String? iconUrl;
  final int pointsRequired;

  Achievement({
    required this.id,
    required this.title,
    this.description,
    this.iconUrl,
    required this.pointsRequired,
  });

  factory Achievement.fromJson(Map<String, dynamic> json) {
    return Achievement(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      iconUrl: json['icon_url'],
      pointsRequired: json['points_required'] ?? 0,
    );
  }

  static List<Achievement> fromJsonList(dynamic body) {
    final List<dynamic> list = body is String ? jsonDecode(body) : body;
    return list.map((e) => Achievement.fromJson(e)).toList();
  }
}