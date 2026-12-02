import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../main.dart' show navigatorKey;

class UserProfileButton extends StatefulWidget {
  const UserProfileButton({super.key});

  @override
  State<UserProfileButton> createState() => _UserProfileButtonState();
}

class _UserProfileButtonState extends State<UserProfileButton> {
  Map<String, dynamic>? _user;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final user = await AuthService.getCurrentUser();
    if (mounted) setState(() => _user = user);
  }

  void _showProfileDialog(BuildContext context) {
    final name = _user?['name'] ?? 'Signed In User';
    final email = _user?['email'] ?? '';
    final role = (_user?['role'] ?? 'Student').toString().toUpperCase();
    final studentId = _user?['student_id'];

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.account_circle, size: 36, color: Colors.blue),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                name,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (email.isNotEmpty) Text("Email: $email"),
            const SizedBox(height: 6),
            Row(
              children: [
                const Text("Role: "),
                Chip(
                  label: Text(
                    role,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                  backgroundColor: role == 'ADMIN'
                      ? Colors.red.shade100
                      : (role == 'FACULTY' ? Colors.orange.shade100 : Colors.blue.shade100),
                  padding: EdgeInsets.zero,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ],
            ),
            if (studentId != null && studentId.toString().isNotEmpty) ...[
              const SizedBox(height: 6),
              Text("ID: $studentId"),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text("Close"),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade50),
            onPressed: () async {
              Navigator.of(ctx).pop();
              await AuthService.logout();
              navigatorKey.currentState?.pushNamedAndRemoveUntil('/login', (r) => false);
            },
            icon: const Icon(Icons.logout, color: Colors.red, size: 18),
            label: const Text("Log Out / Switch Role", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final role = (_user?['role'] ?? '').toString().toUpperCase();
    return IconButton(
      icon: Tooltip(
        message: role.isNotEmpty ? "$role Profile" : "Profile",
        child: const Icon(Icons.account_circle),
      ),
      onPressed: () => _showProfileDialog(context),
    );
  }
}
