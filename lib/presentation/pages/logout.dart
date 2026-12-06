import 'package:flutter/material.dart';

import 'login_page.dart';

/// Logs out by clearing the whole navigation stack back to the login page.
class LogoutButton extends StatelessWidget {
  const LogoutButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      key: const Key('logout_button'),
      tooltip: 'Log out',
      icon: const Icon(Icons.logout),
      onPressed: () {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const LoginPage()),
          (_) => false,
        );
      },
    );
  }
}
