// ============================================================
// FILE: lib/databases/auth_database.dart
// PURPOSE: Handles everything related to the authentication database.
//          This database stores user accounts (email, password, name).
//          Database file name: auth.db
// ============================================================

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/user_model.dart';

class AuthDatabase {
  // A private static instance — this ensures only ONE database connection
  // exists throughout the app (Singleton pattern)
  static Database? _database;

  // This getter returns the existing database OR creates it if it doesn't exist
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  // Opens (or creates) the auth.db file on the device
  Future<Database> _initDatabase() async {
    // Get the path where databases are stored on the device
    final dbPath = await getDatabasesPath();

    // Create the full file path: e.g., /data/user/0/.../databases/auth.db
    final path = join(dbPath, 'auth.db');

    // Open the database; onCreate is called only the FIRST time
    return await openDatabase(
      path,
      version: 1,
      onCreate: _createTable,
    );
  }

  // This runs once when the database is first created
  // It creates the "users" table with the required columns
  Future<void> _createTable(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        first_name TEXT NOT NULL,
        last_name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL
      )
    ''');
  }

  // ─── REGISTER: Insert a new user into the database ───────────────────────
  Future<bool> registerUser(UserModel user) async {
    try {
      final db = await database;

      // Check if email already exists before inserting
      final existing = await db.query(
        'users',
        where: 'email = ?',
        whereArgs: [user.email],
      );

      // If a user with the same email already exists, return false
      if (existing.isNotEmpty) return false;

      // Insert the new user
      await db.insert('users', user.toMap());
      return true;
    } catch (e) {
      // If anything goes wrong, print the error and return false
      print('Register error: $e');
      return false;
    }
  }

  // ─── LOGIN: Check if email + password match a user in the database ────────
  Future<UserModel?> loginUser(String email, String password) async {
    try {
      final db = await database;

      // Query for a user with matching email AND password
      final result = await db.query(
        'users',
        where: 'email = ? AND password = ?',
        whereArgs: [email, password],
      );

      // If a match is found, convert the Map to a UserModel and return it
      if (result.isNotEmpty) {
        return UserModel.fromMap(result.first);
      }

      // No match found
      return null;
    } catch (e) {
      print('Login error: $e');
      return null;
    }
  }
}
