// ============================================================
// FILE: lib/views/splash_screen.dart
// PURPOSE: First screen shown when the app opens.
//          Shows "Welcome" text + rotating dots animation for 3 seconds.
//          Then checks if user is logged in:
//            → If yes: go to HomeScreen
//            → If no: go to LoginScreen
// ============================================================

import 'package:flutter/material.dart';
import '../viewmodels/auth_viewmodel.dart';
import 'home_screen.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  // We need the AuthViewModel to check login status
  final AuthViewModel authViewModel;

  const SplashScreen({super.key, required this.authViewModel});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  // AnimationController drives the rotating dot animation
  late AnimationController _dotController;

  @override
  void initState() {
    super.initState();

    // Create an animation that loops forever, completing every 1 second
    _dotController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(); // "repeat()" makes it loop forever

    // After 3 seconds, check login status and navigate
    Future.delayed(const Duration(seconds: 3), _navigate);
  }

  // Checks if user is already logged in and navigates accordingly
  Future<void> _navigate() async {
    final user = await widget.authViewModel.checkLoggedInUser();

    // Make sure the widget is still on screen before navigating
    if (!mounted) return;

    if (user != null) {
      // User is already logged in — set them and go to HomeScreen
      widget.authViewModel.setCurrentUser(user);
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => HomeScreen(authViewModel: widget.authViewModel)),
      );
    } else {
      // No logged-in user — go to LoginScreen
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => LoginScreen(authViewModel: widget.authViewModel)),
      );
    }
  }

  @override
  void dispose() {
    // Always dispose animation controllers to free memory
    _dotController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // App icon / logo area
            const Icon(
              Icons.storage_rounded,
              size: 72,
              color: Color(0xFF1565C0), // dark blue
            ),
            const SizedBox(height: 24),

            // Welcome text
            const Text(
              'Welcome',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1565C0),
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'CRUD App',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 48),

            // Rotating dots animation
            AnimatedBuilder(
              animation: _dotController,
              builder: (context, child) {
                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(3, (index) {
                    // Each dot is slightly offset in its rotation phase
                    // so they animate in sequence
                    final double delay = index * 0.33;
                    final double animValue =
                        (_dotController.value + delay) % 1.0;

                    // Dot grows and shrinks based on animation value
                    final double scale = 0.5 + 0.5 * _bounce(animValue);

                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      width: 12 * scale,
                      height: 12 * scale,
                      decoration: BoxDecoration(
                        color: const Color(0xFF1565C0),
                        shape: BoxShape.circle,
                      ),
                    );
                  }),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // Creates a smooth bounce effect: 0 → 1 → 0
  double _bounce(double t) {
    return (1 - (2 * t - 1).abs());
  }
}
