import '../utils/json_helpers.dart';

class AppNotification {
  final int id;
  final String title;
  final String message;
  final String type;
  final bool isRead;
  final String? readAt;
  final String createdAt;

  const AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.isRead,
    this.readAt,
    required this.createdAt,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) => AppNotification(
        id: asInt(json['id']),
        title: asString(json['title']),
        message: asString(json['message']),
        type: asString(json['type']),
        isRead: asBool(json['is_read']),
        readAt: asStringOrNull(json['read_at']),
        createdAt: asString(json['created_at']),
      );
}
