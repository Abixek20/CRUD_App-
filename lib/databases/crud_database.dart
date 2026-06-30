// ============================================================
// FILE: lib/databases/crud_database.dart
// PURPOSE: Handles the CRUD database — one per user.
//          The database file is named using the user's email,
//          e.g., user_john_example_com.db
//          Table columns: id, first_name, last_name, contact_no, city
// ============================================================

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/record_model.dart';

class CrudDatabase {
  // The database instance for the currently logged-in user
  static Database? _database;

  // The email of the user whose database is currently open
  static String? _currentUserEmail;

  // Returns the database for the given user email
  // If a different user's database is open, it closes it and opens the new one
  Future<Database> getDatabase(String userEmail) async {
    // If the database is already open for this user, return it
    if (_database != null && _currentUserEmail == userEmail) {
      return _database!;
    }

    // Close any previously open database (different user)
    if (_database != null) {
      await _database!.close();
      _database = null;
    }

    // Open the correct database for this user
    _database = await _initDatabase(userEmail);
    _currentUserEmail = userEmail;
    return _database!;
  }

  // Creates or opens the database file for the given user
  Future<Database> _initDatabase(String userEmail) async {
    final dbPath = await getDatabasesPath();

    // Sanitize the email to use as a filename
    // e.g., "john@example.com" → "john_example_com"
    final sanitizedEmail = userEmail.replaceAll(RegExp(r'[@.]'), '_');
    final fileName = 'crud_$sanitizedEmail.db';
    final path = join(dbPath, fileName);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createTable,
    );
  }

  // Creates the records table on first launch
  Future<void> _createTable(Database db, int version) async {
    await db.execute('''
      CREATE TABLE records (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        first_name TEXT NOT NULL,
        last_name TEXT,
        contact_no INTEGER NOT NULL,
        city TEXT NOT NULL
      )
    ''');
  }

  // ─── CREATE: Insert a new record ─────────────────────────────────────────
  Future<bool> createRecord(String userEmail, RecordModel record) async {
    try {
      final db = await getDatabase(userEmail);
      await db.insert('records', record.toMap());
      return true;
    } catch (e) {
      print('Create record error: $e');
      return false;
    }
  }

  // ─── READ: Fetch all records for this user ────────────────────────────────
  Future<List<RecordModel>> readAllRecords(String userEmail) async {
    try {
      final db = await getDatabase(userEmail);
      final result = await db.query('records');

      // Convert each Map in the result list into a RecordModel object
      return result.map((map) => RecordModel.fromMap(map)).toList();
    } catch (e) {
      print('Read records error: $e');
      return [];
    }
  }

  // ─── UPDATE: Modify an existing record by its id ──────────────────────────
  Future<bool> updateRecord(String userEmail, RecordModel record) async {
    try {
      final db = await getDatabase(userEmail);
      await db.update(
        'records',
        record.toMap(),
        where: 'id = ?',
        whereArgs: [record.id],
      );
      return true;
    } catch (e) {
      print('Update record error: $e');
      return false;
    }
  }

  // ─── DELETE: Remove a record by its id ────────────────────────────────────
  Future<bool> deleteRecord(String userEmail, int id) async {
    try {
      final db = await getDatabase(userEmail);
      await db.delete(
        'records',
        where: 'id = ?',
        whereArgs: [id],
      );
      return true;
    } catch (e) {
      print('Delete record error: $e');
      return false;
    }
  }
}
