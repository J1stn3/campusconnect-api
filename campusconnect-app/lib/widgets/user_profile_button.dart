import 'package:flutter/material.dart';

class UserProfileButton extends StatelessWidget {
  const UserProfileButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'My Profile',
      icon: const Icon(Icons.account_circle),
      onPressed: () => Navigator.pushNamed(context, '/profile'),
    );
  }
}
