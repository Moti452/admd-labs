import 'package:dio/dio.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'firebase_options.dart';
import 'router/app_router.dart';
import 'todos/bloc/todo_bloc.dart';
import 'todos/todo_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // firebase_options.dart e generat de flutterfire configure
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // o singura data, inainte de primul sign-in
  await GoogleSignIn.instance.initialize();
  runApp(
    BlocProvider(
      create: (_) => TodoBloc(TodoRepository(Dio()))..add(LoadTodos()),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Lab 6 App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      routerConfig: router,
    );
  }
}
