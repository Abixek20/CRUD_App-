// ============================================================
// FILE: lib/viewmodels/crud_viewmodel.dart
// PURPOSE: Contains all the logic for Create, Read, Update, Delete.
//          The UI calls these functions; this file talks to the database.
// ============================================================

import 'package:flutter/material.dart';
import '../databases/crud_database.dart';
import '../models/record_model.dart';

class CrudViewModel extends ChangeNotifier {
  final CrudDatabase _crudDb = CrudDatabase();

  // The list of all records for the current user
  List<RecordModel> _records = [];
  List<RecordModel> get records => _records;

  // Loading and error state
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String _message = '';
  String get message => _message;

  // ─── READ: Load all records from the database ─────────────────────────────
  Future<void> loadRecords(String userEmail) async {
    _isLoading = true;
    notifyListeners();

    try {
      _records = await _crudDb.readAllRecords(userEmail);
    } catch (e) {
      _message = 'Failed to load records.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ─── CREATE: Add a new record ─────────────────────────────────────────────
  Future<bool> addRecord(String userEmail, RecordModel record) async {
    try {
      final success = await _crudDb.createRecord(userEmail, record);
      if (success) {
        // Reload the list after adding
        await loadRecords(userEmail);
        _message = 'Record added successfully!';
      } else {
        _message = 'Failed to add record.';
      }
      return success;
    } catch (e) {
      _message = 'Error: $e';
      return false;
    }
  }

  // ─── UPDATE: Edit an existing record ──────────────────────────────────────
  Future<bool> editRecord(String userEmail, RecordModel record) async {
    try {
      final success = await _crudDb.updateRecord(userEmail, record);
      if (success) {
        await loadRecords(userEmail);
        _message = 'Record updated successfully!';
      } else {
        _message = 'Failed to update record.';
      }
      return success;
    } catch (e) {
      _message = 'Error: $e';
      return false;
    }
  }

  // ─── DELETE: Remove a record by id ────────────────────────────────────────
  Future<bool> removeRecord(String userEmail, int id) async {
    try {
      final success = await _crudDb.deleteRecord(userEmail, id);
      if (success) {
        await loadRecords(userEmail);
        _message = 'Record deleted successfully!';
      } else {
        _message = 'Failed to delete record.';
      }
      return success;
    } catch (e) {
      _message = 'Error: $e';
      return false;
    }
  }

  void clearMessage() {
    _message = '';
  }
}
