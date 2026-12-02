import '../utils/json_helpers.dart';

class Announcement {
  final int id;
  final String title;
  final String body;
  final String category;
  final String priority;
  final bool isPinned;
  final String? expiresAt;
  final Map<String, dynamic>? user;
  final String createdAt;

  const Announcement({
    required this.id,
    required this.title,
    required this.body,
    required this.category,
    required this.priority,
    required this.isPinned,
    this.expiresAt,
    this.user,
    required this.createdAt,
  });

  factory Announcement.fromJson(Map<String, dynamic> json) {
    return Announcement(
      id: asInt(json['id']),
      title: asString(json['title']),
      body: asString(json['body']),
      category: asString(json['category']),
      priority: asString(json['priority'], fallback: 'medium'),
      isPinned: asBool(json['is_pinned']),
      expiresAt: asStringOrNull(json['expires_at']),
      user: asStringMap(json['user']),
      createdAt: asString(json['created_at']),
    );
  }
}
