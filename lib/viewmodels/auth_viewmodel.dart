// ============================================================
// FILE: lib/viewmodels/auth_viewmodel.dart
// PURPOSE: Contains all the logic for login, register, logout,
//          and checking if the user is already logged in.
//          The UI (views) calls functions here — no logic in the UI files.
// ============================================================

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../databases/auth_database.dart';
import '../models/user_model.dart';

class AuthViewModel extends ChangeNotifier {
  // Database helper instance
  final AuthDatabase _authDb = AuthDatabase();

  // The currently logged-in user (null if no one is logged in)
  UserModel? _currentUser;
  UserModel? get currentUser => _currentUser;

  // Loading state — used to show a spinner while processing
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  // Error message to show on the screen
  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  // ─── Check if a user is already logged in (on app start) ─────────────────
  // SharedPreferences saves small data even after closing the app.
  // We save the user's email here when they log in.
  Future<UserModel?> checkLoggedInUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final email = prefs.getString('logged_in_email');

      // If no email saved, no one is logged in
      if (email == null) return null;

      // If email exists, fetch the user from the database
      final user = await _authDb.loginUser(email, '');

      // We do a manual lookup since we don't want to check password here
      // Instead, load by email only
      return await _getUserByEmail(email);
    } catch (e) {
      print('Check session error: $e');
      return null;
    }
  }

  // Helper: get user from DB using only email (no password check)
  Future<UserModel?> _getUserByEmail(String email) async {
    try {
      final db = await _authDb.database;
      final result = await db.query(
        'users',
        where: 'email = ?',
        whereArgs: [email],
      );
      if (result.isNotEmpty) {
        return UserModel.fromMap(result.first);
      }
      return null;
    } catch (e) {
      print('Get user by email error: $e');
      return null;
    }
  }

  // ─── REGISTER ─────────────────────────────────────────────────────────────
  Future<bool> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners(); // Tell the UI to rebuild (show loading)

    try {
      final user = UserModel(
        firstName: firstName,
        lastName: lastName,
        email: email,
        password: password,
      );

      final success = await _authDb.registerUser(user);

      if (!success) {
        _errorMessage = 'An account with this email already exists.';
      }

      return success;
    } catch (e) {
      _errorMessage = 'Something went wrong. Please try again.';
      return false;
    } finally {
      // This always runs — hide the loading spinner
      _isLoading = false;
      notifyListeners();
    }
  }

  // ─── LOGIN ────────────────────────────────────────────────────────────────
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      final user = await _authDb.loginUser(email, password);

      if (user != null) {
        // Save the user in memory
        _currentUser = user;

        // Save email to SharedPreferences so the app remembers on next open
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('logged_in_email', email);

        return true;
      } else {
        _errorMessage = 'Invalid email or password.';
        return false;
      }
    } catch (e) {
      _errorMessage = 'Something went wrong. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ─── LOGOUT ───────────────────────────────────────────────────────────────
  Future<void> logout() async {
    try {
      // Remove the saved email from SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('logged_in_email');

      // Clear the current user from memory
      _currentUser = null;
      notifyListeners();
    } catch (e) {
      print('Logout error: $e');
    }
  }

  // Set the current user (used when restoring session on app start)
  void setCurrentUser(UserModel user) {
    _currentUser = user;
    notifyListeners();
  }

  // Clear any error message
  void clearError() {
    _errorMessage = '';
    notifyListeners();
  }
}
