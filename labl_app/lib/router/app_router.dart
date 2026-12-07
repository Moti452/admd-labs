import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

import '../screens/live_screen.dart';
import '../screens/login_screen.dart';
import '../screens/todo_screen.dart';

// copiat din exemplul go_router, nu e exportat de pachet
class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

// fiecare schimbare de auth re-ruleaza redirect, inclusiv primul frame si deep link-urile
final router = GoRouter(
  refreshListenable:
      GoRouterRefreshStream(FirebaseAuth.instance.authStateChanges()),
  redirect: (context, state) {
    final signedIn = FirebaseAuth.instance.currentUser != null;
    final atLogin = state.matchedLocation == '/login';
    if (!signedIn && !atLogin) return '/login';
    if (signedIn && atLogin) return '/';
    // null = ramane unde e, niciodata ruta curenta
    return null;
  },
  routes: [
    GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
    GoRoute(
      path: '/',
      builder: (context, state) => const TodoScreen(),
      routes: [
        // /live, copil al lui / ca sa mearga back
        GoRoute(path: 'live', builder: (context, state) => const LiveScreen()),
      ],
    ),
  ],
);
