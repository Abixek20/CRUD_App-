// ============================================================
// FILE: lib/views/register_screen.dart
// PURPOSE: The registration page.
//          Fields: First Name, Last Name, Email, Password, Confirm Password
//          Validates: email format, password length, password match
//          On success: navigate back to LoginScreen
// ============================================================

import 'package:flutter/material.dart';
import '../viewmodels/auth_viewmodel.dart';

class RegisterScreen extends StatefulWidget {
  final AuthViewModel authViewModel;

  const RegisterScreen({super.key, required this.authViewModel});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  // One controller per input field
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  // For showing/hiding password text
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  // Stores validation error messages for each field
  String? _firstNameError;
  String? _lastNameError;
  String? _emailError;
  String? _passwordError;
  String? _confirmPasswordError;

  // Validates all fields and returns true if everything is correct
  bool _validateFields() {
    bool isValid = true;

    // Reset all errors first
    setState(() {
      _firstNameError = null;
      _lastNameError = null;
      _emailError = null;
      _passwordError = null;
      _confirmPasswordError = null;
    });

    // ── First Name Validation ─────────────────────────────────────────────
    if (_firstNameController.text.trim().isEmpty) {
      _firstNameError = 'First name is required';
      isValid = false;
    }

    // ── Last Name Validation ──────────────────────────────────────────────
    // Last name is required for registration (it's nullable in CRUD records,
    // but a user's last name is required during account creation)
    if (_lastNameController.text.trim().isEmpty) {
      _lastNameError = 'Last name is required';
      isValid = false;
    }

    // ── Email Validation ──────────────────────────────────────────────────
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      _emailError = 'Email is required';
      isValid = false;
    } else if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
      // Simple regex to check if email looks valid (e.g., user@example.com)
      _emailError = 'Enter a valid email address';
      isValid = false;
    }

    // ── Password Validation ───────────────────────────────────────────────
    if (_passwordController.text.isEmpty) {
      _passwordError = 'Password is required';
      isValid = false;
    } else if (_passwordController.text.length < 6) {
      // Minimum 6 characters
      _passwordError = 'Password must be at least 6 characters';
      isValid = false;
    }

    // ── Confirm Password Validation ────────────────────────────────────────
    if (_confirmPasswordController.text.isEmpty) {
      _confirmPasswordError = 'Please confirm your password';
      isValid = false;
    } else if (_passwordController.text != _confirmPasswordController.text) {
      _confirmPasswordError = 'Passwords do not match';
      isValid = false;
    }

    setState(() {}); // Rebuild to show errors
    return isValid;
  }

  // Called when Register button is pressed
  Future<void> _handleRegister() async {
    widget.authViewModel.clearError();

    // Run validation first — if any field is wrong, stop here
    if (!_validateFields()) return;

    final success = await widget.authViewModel.register(
      firstName: _firstNameController.text.trim(),
      lastName: _lastNameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text.trim(),
    );

    if (!mounted) return;

    if (success) {
      // Show a success message and go back to Login
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Account created! Please log in.'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.of(context).pop(); // Go back to LoginScreen
    }
    // If not successful, error message is shown via ListenableBuilder below
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'CRUD App',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: const Color(0xFF1565C0),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white), // white back arrow
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Heading ────────────────────────────────────────────────────
              const Text(
                'Create an account',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A1A2E),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Fill in the details below to register',
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
              const SizedBox(height: 32),

              // ── First Name ─────────────────────────────────────────────────
              _buildLabel('First Name'),
              _buildTextField(
                controller: _firstNameController,
                hint: 'Enter first name',
                icon: Icons.person_outline,
                errorText: _firstNameError,
              ),
              const SizedBox(height: 16),

              // ── Last Name ──────────────────────────────────────────────────
              _buildLabel('Last Name'),
              _buildTextField(
                controller: _lastNameController,
                hint: 'Enter last name',
                icon: Icons.person_outline,
                errorText: _lastNameError,
              ),
              const SizedBox(height: 16),

              // ── Email ──────────────────────────────────────────────────────
              _buildLabel('Email ID'),
              _buildTextField(
                controller: _emailController,
                hint: 'Enter email ID',
                icon: Icons.email_outlined,
                errorText: _emailError,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),

              // ── New Password ───────────────────────────────────────────────
              _buildLabel('New Password'),
              _buildTextField(
                controller: _passwordController,
                hint: 'Enter new password',
                icon: Icons.lock_outline,
                errorText: _passwordError,
                obscureText: _obscurePassword,
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: Colors.grey,
                  ),
                  onPressed: () =>
                      setState(() => _obscurePassword = !_obscurePassword),
                ),
              ),
              const SizedBox(height: 16),

              // ── Confirm Password ───────────────────────────────────────────
              _buildLabel('Confirm Password'),
              _buildTextField(
                controller: _confirmPasswordController,
                hint: 'Confirm password',
                icon: Icons.lock_outline,
                errorText: _confirmPasswordError,
                obscureText: _obscureConfirmPassword,
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscureConfirmPassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: Colors.grey,
                  ),
                  onPressed: () => setState(
                      () => _obscureConfirmPassword = !_obscureConfirmPassword),
                ),
              ),
              const SizedBox(height: 28),

              // ── Global Error from ViewModel ────────────────────────────────
              ListenableBuilder(
                listenable: widget.authViewModel,
                builder: (context, _) {
                  if (widget.authViewModel.errorMessage.isEmpty) {
                    return const SizedBox.shrink();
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

              // ── Register Button ────────────────────────────────────────────
              ListenableBuilder(
                listenable: widget.authViewModel,
                builder: (context, _) {
                  final isLoading = widget.authViewModel.isLoading;
                  return SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: isLoading ? null : _handleRegister,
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
                              'Register',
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
              const SizedBox(height: 24),

              // ── Already have an account link ───────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Already have an account? ',
                    style: TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                  GestureDetector(
                    onTap: () {
                      widget.authViewModel.clearError();
                      Navigator.of(context).pop(); // Go back to LoginScreen
                    },
                    child: const Text(
                      'Login',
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

  // ── Helper: build a field label ──────────────────────────────────────────
  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 14,
          color: Color(0xFF1A1A2E),
        ),
      ),
    );
  }

  // ── Helper: build a styled text field ───────────────────────────────────
  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    String? errorText,
    bool obscureText = false,
    Widget? suffixIcon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: controller,
          obscureText: obscureText,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
            prefixIcon: Icon(icon, color: Colors.grey),
            suffixIcon: suffixIcon,
            filled: true,
            fillColor: errorText != null
                ? Colors.red.shade50 // light red if error
                : const Color(0xFFF5F7FA),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFF1565C0), width: 1.5),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: errorText != null
                  ? const BorderSide(color: Colors.red, width: 1)
                  : BorderSide.none,
            ),
            contentPadding:
                const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
          ),
        ),
        // Show the error message below the field (if any)
        if (errorText != null)
          Padding(
            padding: const EdgeInsets.only(top: 6, left: 4),
            child: Text(
              errorText,
              style: const TextStyle(color: Colors.red, fontSize: 12),
            ),
          ),
      ],
    );
  }
}
