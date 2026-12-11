import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

/// Categories for field expense capture.
enum ExpenseCategory {
  travel('Travel & Transit', Icons.directions_transit_rounded, Color(0xFF1565C0)),
  meals('Meals & Client', Icons.restaurant_rounded, Color(0xFF2E7D32)),
  supplies('Supplies & Gear', Icons.inventory_2_rounded, Color(0xFFEF6C00)),
  lodging('Lodging', Icons.hotel_rounded, Color(0xFF6A1B9A)),
  other('Other', Icons.receipt_long_rounded, Color(0xFF546E7A));

  const ExpenseCategory(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;

  static ExpenseCategory fromName(String? value) {
    return ExpenseCategory.values.firstWhere(
      (c) => c.name == value,
      orElse: () => ExpenseCategory.other,
    );
  }
}

/// Immutable expense record with optional local receipt attachment.
class Expense {
  const Expense({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    this.notes = '',
    this.receiptBase64,
    this.receiptAssetPath,
    this.receiptName,
  });

  final String id;
  final String title;
  final double amount;
  final ExpenseCategory category;
  final DateTime date;
  final String notes;

  /// Base64-encoded image bytes for user-selected local receipts.
  /// Stored inline so attachments survive app restarts on both Android and Web.
  final String? receiptBase64;

  /// Bundled synthetic receipt asset path for demo/mock expenses.
  final String? receiptAssetPath;

  /// Display filename for the attached receipt.
  final String? receiptName;

  bool get hasReceipt =>
      (receiptBase64 != null && receiptBase64!.isNotEmpty) ||
      (receiptAssetPath != null && receiptAssetPath!.isNotEmpty);

  /// Decodes [receiptBase64] safely, returning null if missing or malformed.
  Uint8List? decodeReceiptBytes() {
    if (receiptBase64 == null || receiptBase64!.isEmpty) return null;
    try {
      return base64Decode(receiptBase64!);
    } catch (_) {
      return null;
    }
  }

  Expense copyWith({
    String? id,
    String? title,
    double? amount,
    ExpenseCategory? category,
    DateTime? date,
    String? notes,
    String? receiptBase64,
    String? receiptAssetPath,
    String? receiptName,
    bool clearReceipt = false,
  }) {
    return Expense(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      date: date ?? this.date,
      notes: notes ?? this.notes,
      receiptBase64: clearReceipt ? null : (receiptBase64 ?? this.receiptBase64),
      receiptAssetPath: clearReceipt
          ? null
          : (receiptAssetPath ?? this.receiptAssetPath),
      receiptName: clearReceipt ? null : (receiptName ?? this.receiptName),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'category': category.name,
      'date': date.toIso8601String(),
      'notes': notes,
      'receiptBase64': receiptBase64,
      'receiptAssetPath': receiptAssetPath,
      'receiptName': receiptName,
    };
  }

  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? 'Untitled Expense',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      category: ExpenseCategory.fromName(json['category'] as String?),
      date: DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.now(),
      notes: json['notes'] as String? ?? '',
      receiptBase64: json['receiptBase64'] as String?,
      receiptAssetPath: json['receiptAssetPath'] as String?,
      receiptName: json['receiptName'] as String?,
    );
  }
}
