import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_auth_provider.dart';
import 'admin/admin_home_screen.dart';
import 'login_screen.dart';
import 'student/student_home_screen.dart';

// Decides which screen to show: login, student home or admin home.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AppAuthProvider>();

    if (auth.isCheckingSession) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final user = auth.currentUser;
    if (user == null) return const LoginScreen();
    if (user.isAdmin) return const AdminHomeScreen(); // Admins get a different home
    return const StudentHomeScreen();
  }
}
