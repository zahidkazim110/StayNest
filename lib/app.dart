import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'models/user_role.dart';
import 'screens/home/home_screen.dart';
import 'screens/owner/owner_dashboard_screen.dart';
import 'screens/welcome/welcome_screen.dart';

class StayNestApp extends StatelessWidget {
  /// The role that was signed in when the app was last closed, if any.
  final UserRole? signedInRole;

  const StayNestApp({super.key, this.signedInRole});

  Widget _startScreen() {
    switch (signedInRole) {
      case UserRole.student:
        return const HomeScreen();
      case UserRole.hostelOwner:
        return const OwnerDashboardScreen();
      case null:
        return const WelcomeScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'StayNest',
      theme: AppTheme.lightTheme,
      // Keep layouts stable when the phone's font size is very large or small.
      builder: (context, child) => MediaQuery.withClampedTextScaling(
        minScaleFactor: 0.9,
        maxScaleFactor: 1.2,
        child: child ?? const SizedBox.shrink(),
      ),
      home: _startScreen(),
    );
  }
}
