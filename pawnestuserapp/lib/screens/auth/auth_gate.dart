import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:pawnestuserapp/screens/nav_wrapper.dart';
import 'login_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // 1. Handle Connection State
        // If Firebase is still initializing, show a splash/loader
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(
                color: Color(0xFF4A90E2), // Use your AppTheme primary color
              ),
            ),
          );
        }

        // 2. Check if User exists in Firebase Auth
        if (snapshot.hasData && snapshot.data != null) {
          // The user is authenticated.
          // NavWrapper should handle its own Firestore role-check
          // or simply display the dashboard.
          return const NavWrapper();
        }

        // 3. User is not logged in
        return const LoginScreen();
      },
    );
  }
}