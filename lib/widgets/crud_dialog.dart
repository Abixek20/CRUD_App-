import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:convert';
import '../models/record_model.dart';
import '../viewmodels/crud_viewmodel.dart';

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

  String? _firstNameError;
  String? _contactError;
  String? _cityError;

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

class RecordDetailDialog extends StatefulWidget {
  final CrudViewModel crudViewModel;
  final String userEmail;
  final RecordModel record;

  const RecordDetailDialog({
    super.key,
    required this.crudViewModel,
    required this.userEmail,
    required this.record,
  });

  @override
  State<RecordDetailDialog> createState() => _RecordDetailDialogState();
}

class _RecordDetailDialogState extends State<RecordDetailDialog> {
  late final TextEditingController _firstNameController;
  late final TextEditingController _lastNameController;
  late final TextEditingController _contactController;
  late final TextEditingController _cityController;

  String? _firstNameError;
  String? _contactError;
  String? _cityError;

  @override
  void initState() {
    super.initState();
    _firstNameController =
        TextEditingController(text: widget.record.firstName);
    _lastNameController =
        TextEditingController(text: widget.record.lastName ?? '');
    _contactController =
        TextEditingController(text: widget.record.contactNo.toString());
    _cityController = TextEditingController(text: widget.record.city);
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _contactController.dispose();
    _cityController.dispose();
    super.dispose();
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

  Future<void> _handleSave() async {
    if (!_validate()) return;

    final updated = RecordModel(
      id: widget.record.id,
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

  Future<void> _handleDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const Text('Confirm Delete'),
        content: Text(
          'Are you sure you want to delete the record for '
          '"${widget.record.firstName} ${widget.record.lastName ?? ''}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFC62828)),
            child:
                const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final success = await widget.crudViewModel
        .removeRecord(widget.userEmail, widget.record.id!);

    if (!mounted) return;

    if (success) {
      Navigator.of(context).pop();
      _showSnackBar(context, 'Record deleted successfully!', Colors.green);
    } else {
      _showSnackBar(context, 'Failed to delete record.', Colors.red);
    }
  }

  void _handleDisplayAsJson() {
    final jsonMap = {
      'id': widget.record.id,
      'first_name': _firstNameController.text.trim(),
      'last_name': _lastNameController.text.trim().isEmpty
          ? null
          : _lastNameController.text.trim(),
      'contact_no': int.tryParse(_contactController.text.trim()) ??
          widget.record.contactNo,
      'city': _cityController.text.trim(),
    };

    const encoder = JsonEncoder.withIndent('  ');
    final jsonString = encoder.convert(jsonMap);

    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _dialogTitle('Record as JSON', Icons.data_object,
                  const Color(0xFF6A1B9A)),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F7FA),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: SelectableText(
                  jsonString,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 13,
                    color: Color(0xFF1A1A2E),
                  ),
                ),
              ),
              const SizedBox(height: 20),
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
      ),
    );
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
            final isLoading = widget.crudViewModel.isLoading;
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _dialogTitle('Record #${widget.record.id}',
                    Icons.edit_outlined, const Color(0xFFE65100)),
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
                      child: ElevatedButton(
                        onPressed: isLoading ? null : _handleSave,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1565C0),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                        child: const Text('Save',
                            style: TextStyle(color: Colors.white)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: isLoading ? null : _handleDelete,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFC62828),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                        child: const Text('Delete',
                            style: TextStyle(color: Colors.white)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                        child: const Text('Cancel',
                            style: TextStyle(color: Colors.grey)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _handleDisplayAsJson,
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFF6A1B9A)),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                        child: const Text('Display as JSON',
                            style: TextStyle(
                                color: Color(0xFF6A1B9A), fontSize: 12)),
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

void _showSnackBar(BuildContext context, String message, Color color) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor: color,
      duration: const Duration(seconds: 2),
    ),
  );
}
