// ============================================================
// FILE: lib/views/login_screen.dart
// PURPOSE: The login page.
//          - Has email and password fields
//          - Login button is disabled until both fields are filled
//          - Shows error messages from AuthViewModel
//          - Navigates to HomeScreen on success
//          - Has link to RegisterScreen
// ============================================================

import 'package:flutter/material.dart';
import '../viewmodels/auth_viewmodel.dart';
import 'home_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  final AuthViewModel authViewModel;

  const LoginScreen({super.key, required this.authViewModel});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Controllers let us read what the user typed into the text fields
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // Controls whether the password is shown or hidden
  bool _obscurePassword = true;

  // Tracks if both fields have text (to enable/disable login button)
  bool _canLogin = false;

  @override
  void initState() {
    super.initState();

    // Listen to both text fields — whenever text changes, update _canLogin
    _emailController.addListener(_updateButtonState);
    _passwordController.addListener(_updateButtonState);
  }

  // Called every time either field changes
  void _updateButtonState() {
    setState(() {
      _canLogin = _emailController.text.trim().isNotEmpty &&
          _passwordController.text.trim().isNotEmpty;
    });
  }

  // Called when the login button is pressed
  Future<void> _handleLogin() async {
    // Clear any previous error messages
    widget.authViewModel.clearError();

    final success = await widget.authViewModel.login(
      _emailController.text.trim(),
      _passwordController.text.trim(),
    );

    if (!mounted) return;

    if (success) {
      // Navigate to HomeScreen — replace this screen so user can't go back
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => HomeScreen(authViewModel: widget.authViewModel),
        ),
      );
    }
    // If not successful, the error message is in authViewModel.errorMessage
    // and the UI will rebuild to show it (via setState or ListenableBuilder)
  }

  @override
  void dispose() {
    // Always dispose controllers when the screen is removed
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      // AppBar at the top
      appBar: AppBar(
        title: const Text(
          'CRUD App',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFF1565C0),
        centerTitle: true,
        automaticallyImplyLeading: false, // No back button on login page
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          // Allows scrolling if the keyboard pushes content up
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Heading
              const Text(
                'Login to your account',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A1A2E),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Enter your credentials to continue',
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
              const SizedBox(height: 40),

              // ── Email Field ───────────────────────────────────────────────
              const Text(
                'Email',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: Color(0xFF1A1A2E),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: _inputDecoration('Enter email', Icons.email_outlined),
              ),
              const SizedBox(height: 20),

              // ── Password Field ────────────────────────────────────────────
              const Text(
                'Password',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: Color(0xFF1A1A2E),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _passwordController,
                obscureText: _obscurePassword, // hides the text when true
                decoration: _inputDecoration(
                  'Enter password',
                  Icons.lock_outline,
                ).copyWith(
                  // Suffix icon to toggle password visibility
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: Colors.grey,
                    ),
                    onPressed: () {
                      setState(() => _obscurePassword = !_obscurePassword);
                    },
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // ── Error Message ─────────────────────────────────────────────
              // Uses ListenableBuilder so it rebuilds when authViewModel changes
              ListenableBuilder(
                listenable: widget.authViewModel,
                builder: (context, _) {
                  if (widget.authViewModel.errorMessage.isEmpty) {
                    return const SizedBox.shrink(); // nothing shown
                  }
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Text(
                      widget.authViewModel.errorMessage,
                      style: const TextStyle(color: Colors.red, fontSize: 13),
                    ),
                  );
                },
              ),

              // ── Login Button ──────────────────────────────────────────────
              ListenableBuilder(
                listenable: widget.authViewModel,
                builder: (context, _) {
                  final isLoading = widget.authViewModel.isLoading;
                  return SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      // Button is clickable only when both fields are filled
                      // AND we are not currently loading
                      onPressed: (_canLogin && !isLoading) ? _handleLogin : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1565C0),
                        disabledBackgroundColor: Colors.grey.shade300,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                              'Login',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 28),

              // ── Sign Up Link ──────────────────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'New User? ',
                    style: TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                  GestureDetector(
                    onTap: () {
                      // Navigate to Register Screen
                      widget.authViewModel.clearError();
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => RegisterScreen(
                            authViewModel: widget.authViewModel,
                          ),
                        ),
                      );
                    },
                    child: const Text(
                      'Sign Up',
                      style: TextStyle(
                        color: Color(0xFF1565C0),
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Reusable input decoration ─────────────────────────────────────────────
  InputDecoration _inputDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
      prefixIcon: Icon(icon, color: Colors.grey),
      filled: true,
      fillColor: const Color(0xFFF5F7FA),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide.none, // no border by default
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFF1565C0), width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
    );
  }
}
