// ============================================================
// FILE: lib/widgets/crud_dialog.dart
// PURPOSE: The popup dialog that appears when the user taps
//          "CRUD Operations" on the home screen.
//          Shows 4 buttons: Create, Read, Update, Delete
//          Each button opens a sub-dialog for that operation.
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // for TextInputFormatter
import '../models/record_model.dart';
import '../viewmodels/crud_viewmodel.dart';

// ── Main CRUD Options Dialog ──────────────────────────────────────────────────
// This is the first popup — 4 colored buttons
class CrudOptionsDialog extends StatelessWidget {
  final CrudViewModel crudViewModel;
  final String userEmail;

  const CrudOptionsDialog({
    super.key,
    required this.crudViewModel,
    required this.userEmail,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min, // Dialog only as tall as content
          children: [
            // Dialog title
            const Text(
              'CRUD Operations',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A1A2E),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Choose an operation to perform',
              style: TextStyle(fontSize: 13, color: Colors.grey),
            ),
            const SizedBox(height: 28),

            // ── 4 Operation Buttons ──────────────────────────────────────────
            // Create
            _buildOperationButton(
              context: context,
              label: 'Create',
              subtitle: 'Add a new record',
              icon: Icons.add_circle_outline,
              color: const Color(0xFF1565C0),
              onTap: () {
                Navigator.of(context).pop(); // close this dialog
                showDialog(
                  context: context,
                  builder: (_) => CreateRecordDialog(
                    crudViewModel: crudViewModel,
                    userEmail: userEmail,
                  ),
                );
              },
            ),
            const SizedBox(height: 12),

            // Read
            _buildOperationButton(
              context: context,
              label: 'Read',
              subtitle: 'View all records',
              icon: Icons.list_alt_outlined,
              color: const Color(0xFF2E7D32), // green
              onTap: () {
                Navigator.of(context).pop();
                showDialog(
                  context: context,
                  builder: (_) => ReadRecordsDialog(
                    crudViewModel: crudViewModel,
                    userEmail: userEmail,
                  ),
                );
              },
            ),
            const SizedBox(height: 12),

            // Update
            _buildOperationButton(
              context: context,
              label: 'Update',
              subtitle: 'Edit an existing record',
              icon: Icons.edit_outlined,
              color: const Color(0xFFE65100), // orange
              onTap: () {
                Navigator.of(context).pop();
                showDialog(
                  context: context,
                  builder: (_) => UpdateRecordDialog(
                    crudViewModel: crudViewModel,
                    userEmail: userEmail,
                  ),
                );
              },
            ),
            const SizedBox(height: 12),

            // Delete
            _buildOperationButton(
              context: context,
              label: 'Delete',
              subtitle: 'Remove a record',
              icon: Icons.delete_outline,
              color: const Color(0xFFC62828), // red
              onTap: () {
                Navigator.of(context).pop();
                showDialog(
                  context: context,
                  builder: (_) => DeleteRecordDialog(
                    crudViewModel: crudViewModel,
                    userEmail: userEmail,
                  ),
                );
              },
            ),
            const SizedBox(height: 20),

            // Cancel
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                'Cancel',
                style: TextStyle(color: Colors.grey),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Reusable button widget for each CRUD operation
  Widget _buildOperationButton({
    required BuildContext context,
    required String label,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 26),
            const SizedBox(width: 14),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── CREATE Record Dialog ──────────────────────────────────────────────────────
class CreateRecordDialog extends StatefulWidget {
  final CrudViewModel crudViewModel;
  final String userEmail;

  const CreateRecordDialog({
    super.key,
    required this.crudViewModel,
    required this.userEmail,
  });

  @override
  State<CreateRecordDialog> createState() => _CreateRecordDialogState();
}

class _CreateRecordDialogState extends State<CreateRecordDialog> {
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _contactController = TextEditingController();
  final _cityController = TextEditingController();

  // Field-level error messages
  String? _firstNameError;
  String? _contactError;
  String? _cityError;

  // Validate required fields
  bool _validate() {
    bool valid = true;
    setState(() {
      _firstNameError = null;
      _contactError = null;
      _cityError = null;
    });

    if (_firstNameController.text.trim().isEmpty) {
      _firstNameError = 'First name is required';
      valid = false;
    }
    if (_contactController.text.trim().isEmpty) {
      _contactError = 'Contact number is required';
      valid = false;
    } else if (_contactController.text.trim().length < 7) {
      _contactError = 'Enter a valid contact number';
      valid = false;
    }
    if (_cityController.text.trim().isEmpty) {
      _cityError = 'City is required';
      valid = false;
    }

    setState(() {});
    return valid;
  }

  Future<void> _handleCreate() async {
    if (!_validate()) return;

    final record = RecordModel(
      firstName: _firstNameController.text.trim(),
      lastName: _lastNameController.text.trim().isEmpty
          ? null
          : _lastNameController.text.trim(),
      contactNo: int.parse(_contactController.text.trim()),
      city: _cityController.text.trim(),
    );

    final success =
        await widget.crudViewModel.addRecord(widget.userEmail, record);

    if (!mounted) return;

    if (success) {
      Navigator.of(context).pop();
      _showSnackBar(context, 'Record created successfully!', Colors.green);
    } else {
      _showSnackBar(context, 'Failed to create record.', Colors.red);
    }
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _contactController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _dialogTitle('Create New Record', Icons.add_circle_outline,
                const Color(0xFF1565C0)),
            const SizedBox(height: 20),

            // First Name (required)
            _fieldLabel('First Name *'),
            _inputField(
              controller: _firstNameController,
              hint: 'Enter first name',
              errorText: _firstNameError,
            ),
            const SizedBox(height: 14),

            // Last Name (optional)
            _fieldLabel('Last Name (optional)'),
            _inputField(
              controller: _lastNameController,
              hint: 'Enter last name',
            ),
            const SizedBox(height: 14),

            // Contact No (required, numbers only)
            _fieldLabel('Contact No *'),
            _inputField(
              controller: _contactController,
              hint: 'Enter contact number',
              errorText: _contactError,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly // numbers only
              ],
            ),
            const SizedBox(height: 14),

            // City (required)
            _fieldLabel('City *'),
            _inputField(
              controller: _cityController,
              hint: 'Enter city',
              errorText: _cityError,
            ),
            const SizedBox(height: 24),

            // Buttons row
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text('Cancel',
                        style: TextStyle(color: Colors.grey)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ListenableBuilder(
                    listenable: widget.crudViewModel,
                    builder: (context, _) {
                      return ElevatedButton(
                        onPressed: widget.crudViewModel.isLoading
                            ? null
                            : _handleCreate,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1565C0),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                        child: widget.crudViewModel.isLoading
                            ? const SizedBox(
                                height: 18,
                                width: 18,
                                child: CircularProgressIndicator(
                                    color: Colors.white, strokeWidth: 2))
                            : const Text('Create',
                                style: TextStyle(color: Colors.white)),
                      );
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── READ Records Dialog ───────────────────────────────────────────────────────
class ReadRecordsDialog extends StatefulWidget {
  final CrudViewModel crudViewModel;
  final String userEmail;

  const ReadRecordsDialog({
    super.key,
    required this.crudViewModel,
    required this.userEmail,
  });

  @override
  State<ReadRecordsDialog> createState() => _ReadRecordsDialogState();
}

class _ReadRecordsDialogState extends State<ReadRecordsDialog> {
  @override
  void initState() {
    super.initState();
    // Load records as soon as this dialog opens
    widget.crudViewModel.loadRecords(widget.userEmail);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        // Fixed max height so the dialog doesn't overflow
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.75,
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _dialogTitle('All Records', Icons.list_alt_outlined,
                const Color(0xFF2E7D32)),
            const SizedBox(height: 16),

            // Scrollable list of records
            Flexible(
              child: ListenableBuilder(
                listenable: widget.crudViewModel,
                builder: (context, _) {
                  if (widget.crudViewModel.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final records = widget.crudViewModel.records;

                  if (records.isEmpty) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text(
                          'No records found.\nTap Create to add one.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey, fontSize: 14),
                        ),
                      ),
                    );
                  }

                  // Show each record as a card
                  return ListView.separated(
                    shrinkWrap: true,
                    itemCount: records.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final r = records[index];
                      return Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF5F7FA),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // ID badge + name
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF1565C0),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    '#${r.id}',
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  '${r.firstName} ${r.lastName ?? ''}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                    color: Color(0xFF1A1A2E),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            _recordRow(Icons.phone_outlined,
                                r.contactNo.toString()),
                            const SizedBox(height: 4),
                            _recordRow(Icons.location_city_outlined, r.city),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),

            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Close',
                    style: TextStyle(color: Color(0xFF1565C0))),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _recordRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 14, color: Colors.grey),
        const SizedBox(width: 6),
        Text(text, style: const TextStyle(fontSize: 13, color: Colors.grey)),
      ],
    );
  }
}

// ── UPDATE Record Dialog ──────────────────────────────────────────────────────
class UpdateRecordDialog extends StatefulWidget {
  final CrudViewModel crudViewModel;
  final String userEmail;

  const UpdateRecordDialog({
    super.key,
    required this.crudViewModel,
    required this.userEmail,
  });

  @override
  State<UpdateRecordDialog> createState() => _UpdateRecordDialogState();
}

class _UpdateRecordDialogState extends State<UpdateRecordDialog> {
  // Step 1: user picks a record from dropdown
  // Step 2: user edits the fields
  RecordModel? _selectedRecord;

  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _contactController = TextEditingController();
  final _cityController = TextEditingController();

  String? _firstNameError;
  String? _contactError;
  String? _cityError;

  @override
  void initState() {
    super.initState();
    // Load records to populate the dropdown
    widget.crudViewModel.loadRecords(widget.userEmail);
  }

  // When user selects a record, fill the fields with its data
  void _onRecordSelected(RecordModel record) {
    setState(() {
      _selectedRecord = record;
      _firstNameController.text = record.firstName;
      _lastNameController.text = record.lastName ?? '';
      _contactController.text = record.contactNo.toString();
      _cityController.text = record.city;
    });
  }

  bool _validate() {
    bool valid = true;
    setState(() {
      _firstNameError = null;
      _contactError = null;
      _cityError = null;
    });

    if (_firstNameController.text.trim().isEmpty) {
      _firstNameError = 'First name is required';
      valid = false;
    }
    if (_contactController.text.trim().isEmpty) {
      _contactError = 'Contact number is required';
      valid = false;
    }
    if (_cityController.text.trim().isEmpty) {
      _cityError = 'City is required';
      valid = false;
    }

    setState(() {});
    return valid;
  }

  Future<void> _handleUpdate() async {
    if (_selectedRecord == null || !_validate()) return;

    final updated = RecordModel(
      id: _selectedRecord!.id, // keep the same id
      firstName: _firstNameController.text.trim(),
      lastName: _lastNameController.text.trim().isEmpty
          ? null
          : _lastNameController.text.trim(),
      contactNo: int.parse(_contactController.text.trim()),
      city: _cityController.text.trim(),
    );

    final success =
        await widget.crudViewModel.editRecord(widget.userEmail, updated);

    if (!mounted) return;

    if (success) {
      Navigator.of(context).pop();
      _showSnackBar(context, 'Record updated successfully!', Colors.green);
    } else {
      _showSnackBar(context, 'Failed to update record.', Colors.red);
    }
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _contactController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ListenableBuilder(
          listenable: widget.crudViewModel,
          builder: (context, _) {
            final records = widget.crudViewModel.records;

            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _dialogTitle('Update Record', Icons.edit_outlined,
                    const Color(0xFFE65100)),
                const SizedBox(height: 20),

                // ── Step 1: Pick a record ─────────────────────────────────
                _fieldLabel('Select Record to Update'),
                const SizedBox(height: 8),

                if (records.isEmpty)
                  const Text('No records available.',
                      style: TextStyle(color: Colors.grey))
                else
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F7FA),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<RecordModel>(
                        isExpanded: true,
                        hint: const Text('Choose a record'),
                        value: _selectedRecord,
                        items: records.map((r) {
                          return DropdownMenuItem(
                            value: r,
                            child: Text('#${r.id} — ${r.firstName} ${r.lastName ?? ''}'),
                          );
                        }).toList(),
                        onChanged: (r) {
                          if (r != null) _onRecordSelected(r);
                        },
                      ),
                    ),
                  ),

                // ── Step 2: Edit fields (only shown after selecting a record)
                if (_selectedRecord != null) ...[
                  const SizedBox(height: 20),
                  _fieldLabel('First Name *'),
                  _inputField(
                    controller: _firstNameController,
                    hint: 'Enter first name',
                    errorText: _firstNameError,
                  ),
                  const SizedBox(height: 14),

                  _fieldLabel('Last Name (optional)'),
                  _inputField(
                    controller: _lastNameController,
                    hint: 'Enter last name',
                  ),
                  const SizedBox(height: 14),

                  _fieldLabel('Contact No *'),
                  _inputField(
                    controller: _contactController,
                    hint: 'Enter contact number',
                    errorText: _contactError,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                  const SizedBox(height: 14),

                  _fieldLabel('City *'),
                  _inputField(
                    controller: _cityController,
                    hint: 'Enter city',
                    errorText: _cityError,
                  ),
                  const SizedBox(height: 24),

                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(context).pop(),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10)),
                          ),
                          child: const Text('Cancel',
                              style: TextStyle(color: Colors.grey)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: widget.crudViewModel.isLoading
                              ? null
                              : _handleUpdate,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFE65100),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10)),
                          ),
                          child: widget.crudViewModel.isLoading
                              ? const SizedBox(
                                  height: 18,
                                  width: 18,
                                  child: CircularProgressIndicator(
                                      color: Colors.white, strokeWidth: 2))
                              : const Text('Update',
                                  style: TextStyle(color: Colors.white)),
                        ),
                      ),
                    ],
                  ),
                ] else ...[
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Cancel',
                          style: TextStyle(color: Colors.grey)),
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

// ── DELETE Record Dialog ──────────────────────────────────────────────────────
class DeleteRecordDialog extends StatefulWidget {
  final CrudViewModel crudViewModel;
  final String userEmail;

  const DeleteRecordDialog({
    super.key,
    required this.crudViewModel,
    required this.userEmail,
  });

  @override
  State<DeleteRecordDialog> createState() => _DeleteRecordDialogState();
}

class _DeleteRecordDialogState extends State<DeleteRecordDialog> {
  RecordModel? _selectedRecord;

  @override
  void initState() {
    super.initState();
    widget.crudViewModel.loadRecords(widget.userEmail);
  }

  Future<void> _handleDelete() async {
    if (_selectedRecord == null) return;

    // Show a confirmation dialog before deleting
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const Text('Confirm Delete'),
        content: Text(
          'Are you sure you want to delete the record for '
          '"${_selectedRecord!.firstName} ${_selectedRecord!.lastName ?? ''}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFC62828),
            ),
            child:
                const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final success = await widget.crudViewModel.removeRecord(
      widget.userEmail,
      _selectedRecord!.id!,
    );

    if (!mounted) return;

    if (success) {
      Navigator.of(context).pop();
      _showSnackBar(context, 'Record deleted successfully!', Colors.green);
    } else {
      _showSnackBar(context, 'Failed to delete record.', Colors.red);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ListenableBuilder(
          listenable: widget.crudViewModel,
          builder: (context, _) {
            final records = widget.crudViewModel.records;

            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _dialogTitle('Delete Record', Icons.delete_outline,
                    const Color(0xFFC62828)),
                const SizedBox(height: 20),

                _fieldLabel('Select Record to Delete'),
                const SizedBox(height: 8),

                if (records.isEmpty)
                  const Text('No records available.',
                      style: TextStyle(color: Colors.grey))
                else
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F7FA),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<RecordModel>(
                        isExpanded: true,
                        hint: const Text('Choose a record'),
                        value: _selectedRecord,
                        items: records.map((r) {
                          return DropdownMenuItem(
                            value: r,
                            child: Text(
                                '#${r.id} — ${r.firstName} ${r.lastName ?? ''}'),
                          );
                        }).toList(),
                        onChanged: (r) => setState(() => _selectedRecord = r),
                      ),
                    ),
                  ),

                if (_selectedRecord != null) ...[
                  const SizedBox(height: 16),
                  // Preview of the record to be deleted
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.red.shade200),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${_selectedRecord!.firstName} ${_selectedRecord!.lastName ?? ''}',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                        Text('Contact: ${_selectedRecord!.contactNo}',
                            style: const TextStyle(
                                fontSize: 13, color: Colors.grey)),
                        Text('City: ${_selectedRecord!.city}',
                            style: const TextStyle(
                                fontSize: 13, color: Colors.grey)),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                        child: const Text('Cancel',
                            style: TextStyle(color: Colors.grey)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: (_selectedRecord != null &&
                                !widget.crudViewModel.isLoading)
                            ? _handleDelete
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFC62828),
                          disabledBackgroundColor: Colors.grey.shade300,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                        child: widget.crudViewModel.isLoading
                            ? const SizedBox(
                                height: 18,
                                width: 18,
                                child: CircularProgressIndicator(
                                    color: Colors.white, strokeWidth: 2))
                            : const Text('Delete',
                                style: TextStyle(color: Colors.white)),
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

// ── Shared Helpers (used by all dialogs above) ────────────────────────────────

// Dialog title row with icon and text
Widget _dialogTitle(String title, IconData icon, Color color) {
  return Row(
    children: [
      Icon(icon, color: color, size: 24),
      const SizedBox(width: 10),
      Text(
        title,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    ],
  );
}

// Label above each field
Widget _fieldLabel(String text) {
  return Text(
    text,
    style: const TextStyle(
      fontWeight: FontWeight.w600,
      fontSize: 13,
      color: Color(0xFF1A1A2E),
    ),
  );
}

// Reusable styled input field for the dialogs
Widget _inputField({
  required TextEditingController controller,
  required String hint,
  String? errorText,
  TextInputType keyboardType = TextInputType.text,
  List<TextInputFormatter>? inputFormatters,
}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      TextField(
        controller: controller,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.grey, fontSize: 13),
          filled: true,
          fillColor: errorText != null
              ? Colors.red.shade50
              : const Color(0xFFF5F7FA),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide:
                const BorderSide(color: Color(0xFF1565C0), width: 1.5),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: errorText != null
                ? const BorderSide(color: Colors.red, width: 1)
                : BorderSide.none,
          ),
          contentPadding:
              const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
        ),
      ),
      if (errorText != null)
        Padding(
          padding: const EdgeInsets.only(top: 4, left: 4),
          child: Text(errorText,
              style: const TextStyle(color: Colors.red, fontSize: 11)),
        ),
    ],
  );
}

// Show a snackbar message (used after CRUD operations)
void _showSnackBar(BuildContext context, String message, Color color) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor: color,
      duration: const Duration(seconds: 2),
    ),
  );
}
