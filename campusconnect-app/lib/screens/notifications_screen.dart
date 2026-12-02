import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/notification.dart';
import '../widgets/loading_error_widget.dart';
import '../widgets/user_profile_button.dart';

class NotificationsScreen extends StatefulWidget {
  final VoidCallback? onNotificationRead;
  const NotificationsScreen({super.key, this.onNotificationRead});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  bool _isLoading = true;
  String? _error;
  List<AppNotification> _notifications = [];
  int _unreadCount = 0;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final result = await ApiService().getNotifications();
      final raw = result['notifications'] as List? ?? [];
      final list = raw
          .map((j) => AppNotification.fromJson(Map<String, dynamic>.from(j as Map)))
          .toList();
      if (!mounted) return;
      setState(() {
        _notifications = list;
        _unreadCount = (result['unread_count'] as num?)?.toInt() ?? 0;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = ApiService.errorMessage(e, 'Could not load notifications.');
        _isLoading = false;
      });
    }
  }

  Future<void> _markAsRead(AppNotification n) async {
    if (n.isRead) return;
    try {
      await ApiService().markNotificationRead(n.id);
      if (!mounted) return;
      setState(() {
        final idx = _notifications.indexWhere((x) => x.id == n.id);
        if (idx != -1) {
          _notifications[idx] = AppNotification(
            id: n.id,
            title: n.title,
            message: n.message,
            type: n.type,
            isRead: true,
            readAt: DateTime.now().toIso8601String(),
            createdAt: n.createdAt,
          );
          _unreadCount = (_unreadCount - 1).clamp(0, 999);
        }
      });
      widget.onNotificationRead?.call();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(ApiService.errorMessage(e, 'Failed to mark as read.'))),
      );
    }
  }

  Future<void> _delete(AppNotification n) async {
    try {
      await ApiService().deleteNotification(n.id);
      if (!mounted) return;
      setState(() {
        _notifications.removeWhere((x) => x.id == n.id);
        if (!n.isRead) {
          _unreadCount = (_unreadCount - 1).clamp(0, 999);
          widget.onNotificationRead?.call();
        }
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(ApiService.errorMessage(e, 'Failed to delete notification.'))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Notifications ($_unreadCount unread)'),
        actions: const [UserProfileButton()],
      ),
      body: LoadingErrorWidget(
        isLoading: _isLoading,
        error: _error,
        onRetry: _loadNotifications,
        child: _notifications.isEmpty
            ? const Center(child: Text('No notifications.'))
            : ListView.builder(
                itemCount: _notifications.length,
                itemBuilder: (ctx, i) {
                  final n = _notifications[i];
                  return Dismissible(
                    key: ValueKey(n.id),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      color: Colors.red,
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 16),
                      child: const Icon(Icons.delete, color: Colors.white),
                    ),
                    onDismissed: (_) => _delete(n),
                    child: ListTile(
                      tileColor: n.isRead ? null : Colors.blue.shade50,
                      leading: Icon(
                        n.isRead ? Icons.notifications_none : Icons.notifications_active,
                        color: n.isRead ? Colors.grey : Colors.blue,
                      ),
                      title: Text(
                        n.title,
                        style: TextStyle(
                          fontWeight: n.isRead ? FontWeight.normal : FontWeight.bold,
                        ),
                      ),
                      subtitle: Text(
                        n.message,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: n.isRead
                          ? null
                          : const Icon(Icons.circle, color: Colors.blue, size: 10),
                      onTap: () => _markAsRead(n),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
