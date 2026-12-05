import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../widgets/app_bottom_nav.dart';
import 'login_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: AuthService().authStateChanges,
      builder: (context, snapshot) {
        // Wait until Firebase checks the session.
        if (snapshot.connectionState ==
            ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        // User is authenticated.
        if (snapshot.hasData) {
          return const AppBottomNav();
        }

        // User is not authenticated.
        return const LoginScreen();
      },
    );
  }
}