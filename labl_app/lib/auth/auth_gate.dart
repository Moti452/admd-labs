import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../screens/login_screen.dart';
import '../screens/splash_screen.dart';
import '../screens/todo_screen.dart';

// task I, inlocuit de go_router in main (redirect + refreshListenable pe acelasi stream)
// nu cache-uim currentUser, ascultam stream-ul
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SplashScreen();
        }
        final user = snapshot.data;
        return user == null ? const LoginScreen() : const TodoScreen();
      },
    );
  }
}
