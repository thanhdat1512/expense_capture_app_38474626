import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../data/mock_expenses.dart';
import '../models/expense.dart';
import '../state/expense_controller.dart';
import '../widgets/receipt_preview.dart';

/// Form screen to enter a new expense or edit an existing one,
/// including local receipt attachment and live preview.
class ExpenseFormScreen extends StatefulWidget {
  const ExpenseFormScreen({
    super.key,
    required this.controller,
    this.existingExpense,
  });

  final ExpenseController controller;
  final Expense? existingExpense;

  @override
  State<ExpenseFormScreen> createState() => _ExpenseFormScreenState();
}

class _ExpenseFormScreenState extends State<ExpenseFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();

  late final TextEditingController _titleController;
  late final TextEditingController _amountController;
  late final TextEditingController _notesController;

  late ExpenseCategory _category;
  late DateTime _selectedDate;
  String? _receiptBase64;
  String? _receiptAssetPath;
  String? _receiptName;
  bool _isSaving = false;

  bool get _isEditing => widget.existingExpense != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingExpense;
    _titleController = TextEditingController(text: existing?.title ?? '');
    _amountController = TextEditingController(
      text: existing != null ? existing.amount.toStringAsFixed(2) : '',
    );
    _notesController = TextEditingController(text: existing?.notes ?? '');
    _category = existing?.category ?? ExpenseCategory.travel;
    _selectedDate = existing?.date ?? DateTime.now();
    _receiptBase64 = existing?.receiptBase64;
    _receiptAssetPath = existing?.receiptAssetPath;
    _receiptName = existing?.receiptName;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(now.year + 1, 12, 31),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _pickLocalReceipt(ImageSource source) async {
    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        imageQuality: 65,
      );
      if (file == null) return;

      final bytes = await file.readAsBytes();
      if (!mounted) return;

      setState(() {
        _receiptBase64 = base64Encode(bytes);
        _receiptAssetPath = null;
        _receiptName = file.name;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not load receipt image: $e')),
      );
    }
  }

  Future<void> _chooseSampleReceipt() async {
    final selected = await showModalBottomSheet<SampleReceiptOption>(
      context: context,
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Text(
                  'Select Synthetic Sample Receipt',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
              ...sampleReceiptOptions.map(
                (option) => ListTile(
                  leading: const Icon(Icons.receipt_long_rounded),
                  title: Text(option.label),
                  subtitle: Text(option.fileName),
                  onTap: () => Navigator.of(ctx).pop(option),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );

    if (selected != null) {
      setState(() {
        _receiptAssetPath = selected.assetPath;
        _receiptBase64 = null;
        _receiptName = selected.fileName;
      });
    }
  }

  void _clearReceipt() {
    setState(() {
      _receiptBase64 = null;
      _receiptAssetPath = null;
      _receiptName = null;
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    final amount = double.parse(_amountController.text.trim().replaceAll(',', '.'));
    final existing = widget.existingExpense;

    final expense = Expense(
      id: existing?.id ?? 'exp-${DateTime.now().millisecondsSinceEpoch}',
      title: _titleController.text.trim(),
      amount: amount,
      category: _category,
      date: _selectedDate,
      notes: _notesController.text.trim(),
      receiptBase64: _receiptBase64,
      receiptAssetPath: _receiptAssetPath,
      receiptName: _receiptName,
    );

    if (_isEditing) {
      await widget.controller.updateExpense(expense);
    } else {
      await widget.controller.addExpense(expense);
    }

    if (mounted) {
      Navigator.of(context).pop(expense);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasReceipt =
        (_receiptBase64 != null && _receiptBase64!.isNotEmpty) ||
        (_receiptAssetPath != null && _receiptAssetPath!.isNotEmpty);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Expense' : 'New Expense'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      key: const Key('title_field'),
                      controller: _titleController,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Expense Title *',
                        hintText: 'e.g., Client Lunch or Airport Taxi',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.description_outlined),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter an expense title';
                        }
                        if (value.trim().length < 2) {
                          return 'Title must be at least 2 characters';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      key: const Key('amount_field'),
                      controller: _amountController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Amount (USD) *',
                        hintText: '0.00',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.attach_money_rounded),
                      ),
                      validator: (value) {
                        final raw = value?.trim().replaceAll(',', '.') ?? '';
                        if (raw.isEmpty) {
                          return 'Please enter an amount';
                        }
                        final parsed = double.tryParse(raw);
                        if (parsed == null) {
                          return 'Enter a valid number (e.g., 24.50)';
                        }
                        if (parsed <= 0) {
                          return 'Amount must be greater than 0';
                        }
                        if (parsed > 1000000) {
                          return 'Amount exceeds prototype limit (\$1,000,000)';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<ExpenseCategory>(
                      initialValue: _category,
                      decoration: const InputDecoration(
                        labelText: 'Category',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.category_outlined),
                      ),
                      items: ExpenseCategory.values.map((cat) {
                        return DropdownMenuItem(
                          value: cat,
                          child: Row(
                            children: [
                              Icon(cat.icon, size: 18, color: cat.color),
                              const SizedBox(width: 8),
                              Text(cat.label),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _category = val);
                      },
                    ),
                    const SizedBox(height: 14),
                    InkWell(
                      onTap: _pickDate,
                      borderRadius: BorderRadius.circular(8),
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Expense Date',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.calendar_today_outlined),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(DateFormat.yMMMd().format(_selectedDate)),
                            const Icon(Icons.arrow_drop_down_rounded),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      key: const Key('notes_field'),
                      controller: _notesController,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Notes (Optional)',
                        hintText: 'Project code, attendees, or context',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.notes_rounded),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Local Receipt Attachment & Preview',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () =>
                              _pickLocalReceipt(ImageSource.gallery),
                          icon: const Icon(Icons.photo_library_outlined),
                          label: const Text('Pick Local Image'),
                        ),
                        if (!kIsWeb)
                          OutlinedButton.icon(
                            onPressed: () =>
                                _pickLocalReceipt(ImageSource.camera),
                            icon: const Icon(Icons.camera_alt_outlined),
                            label: const Text('Camera'),
                          ),
                        OutlinedButton.icon(
                          onPressed: _chooseSampleReceipt,
                          icon: const Icon(Icons.receipt_outlined),
                          label: const Text('Use Sample Receipt'),
                        ),
                        if (hasReceipt)
                          TextButton.icon(
                            onPressed: _clearReceipt,
                            icon: Icon(
                              Icons.close_rounded,
                              color: theme.colorScheme.error,
                            ),
                            label: Text(
                              'Remove',
                              style: TextStyle(color: theme.colorScheme.error),
                            ),
                          ),
                      ],
                    ),
                    if (_receiptName != null && _receiptName!.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        'Attached: $_receiptName',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: 10),
                    ReceiptPreviewBox(
                      receiptBase64: _receiptBase64,
                      receiptAssetPath: _receiptAssetPath,
                      receiptName: _receiptName,
                      height: 200,
                    ),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      key: const Key('save_expense_button'),
                      onPressed: _isSaving ? null : _save,
                      icon: const Icon(Icons.save_rounded),
                      label: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Text(
                          _isEditing ? 'Update Expense' : 'Save Expense',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
