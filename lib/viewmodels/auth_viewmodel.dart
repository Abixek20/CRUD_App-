import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../databases/auth_database.dart';
import '../models/user_model.dart';

class AuthViewModel extends ChangeNotifier {
  final AuthDatabase _authDb = AuthDatabase();

  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: [
      'email',
      'profile',
      'https://www.googleapis.com/auth/spreadsheets',
      'https://www.googleapis.com/auth/drive.file',
    ],
  );

  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  UserModel? _currentUser;
  UserModel? get currentUser => _currentUser;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  GoogleSignIn get googleSignIn => _googleSignIn;

  Future<UserModel?> checkLoggedInUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final email = prefs.getString('logged_in_email');
      if (email == null) return null;
      return await _getUserByEmail(email);
    } catch (e) {
      print('Check session error: $e');
      return null;
    }
  }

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

  Future<bool> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();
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
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();
    try {
      final user = await _authDb.loginUser(email, password);
      if (user != null) {
        _currentUser = user;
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

  Future<bool> loginWithGoogle() async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();
    try {
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        _isLoading = false;
        notifyListeners();
        return false;
      }

      final googleAuth = await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential =
          await _firebaseAuth.signInWithCredential(credential);
      final firebaseUser = userCredential.user;

      if (firebaseUser == null || firebaseUser.email == null) {
        _errorMessage = 'Google sign-in failed. Please try again.';
        return false;
      }

      final email = firebaseUser.email!;
      final displayName = firebaseUser.displayName ?? 'Google User';
      final nameParts = displayName.trim().split(' ');
      final firstName = nameParts.first;
      final lastName =
          nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '';

      UserModel? existingUser = await _getUserByEmail(email);

      if (existingUser == null) {
        final newUser = UserModel(
          firstName: firstName,
          lastName: lastName,
          email: email,
          password: '',
        );
        await _authDb.registerUser(newUser);
        existingUser = await _getUserByEmail(email);
      }

      if (existingUser == null) {
        _errorMessage = 'Could not create local account. Please try again.';
        return false;
      }

      _currentUser = existingUser;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('logged_in_email', email);
      return true;
    } catch (e) {
      _errorMessage = 'Google sign-in failed. Please try again.';
      print('Google sign-in error: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  bool get isGoogleUser =>
      _googleSignIn.currentUser != null &&
      (_currentUser?.password == '' || _currentUser?.password == null);

  Future<void> logout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('logged_in_email');
      await _googleSignIn.signOut();
      await _firebaseAuth.signOut();
      _currentUser = null;
      notifyListeners();
    } catch (e) {
      print('Logout error: $e');
    }
  }

  void setCurrentUser(UserModel user) {
    _currentUser = user;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = '';
    notifyListeners();
  }
}
