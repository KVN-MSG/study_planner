import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'providers/app_auth_provider.dart';
import 'providers/category_provider.dart';
import 'providers/task_provider.dart';
import 'repositories/auth_repository.dart';
import 'repositories/category_repository.dart';
import 'repositories/task_repository.dart';
import 'screens/auth_gate.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized(); // Needed before Firebase starts
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const StudyPlannerApp());
}

class StudyPlannerApp extends StatelessWidget {
  const StudyPlannerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AppAuthProvider(FirebaseAuthRepository()),
        ),
        ChangeNotifierProxyProvider<AppAuthProvider, TaskProvider>(
          lazy: false, // Update straight away on login and logout
          create: (_) => TaskProvider(FirestoreTaskRepository()),
          update: (_, auth, tasks) => tasks!..setUser(auth.currentUser), // Reload tasks when user changes
        ),
        ChangeNotifierProxyProvider<AppAuthProvider, CategoryProvider>(
          lazy: false,
          create: (_) => CategoryProvider(FirestoreCategoryRepository()),
          update: (_, auth, categories) => categories!..setUser(auth.currentUser),
        ),
      ],
      child: MaterialApp(
        title: 'Study Planner',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
          inputDecorationTheme: const InputDecorationTheme(
            border: OutlineInputBorder(),
          ),
        ),
        home: const AuthGate(),
      ),
    );
  }
}
