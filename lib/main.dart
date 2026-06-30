// ============================================================
// FILE: lib/main.dart
// PURPOSE: The entry point of the Flutter app.
//          Creates the AuthViewModel once and passes it down
//          to all screens that need it.
//          The first screen is always the SplashScreen.
// ============================================================

import 'package:flutter/material.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'views/splash_screen.dart';

void main() {
  // Ensures Flutter engine is initialized before running the app
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Create ONE AuthViewModel for the whole app lifecycle.
    // We pass it manually to each screen that needs it.
    // This is simpler than using Provider for a beginner project.
    final authViewModel = AuthViewModel();

    return MaterialApp(
      title: 'CRUD App',
      debugShowCheckedModeBanner: false, // hides the red "debug" banner

      // Global theme — sets default colors for the whole app
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1565C0),
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
        scaffoldBackgroundColor: Colors.white,
      ),

      // Start with the SplashScreen
      home: SplashScreen(authViewModel: authViewModel),
    );
  }
}
