import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../data/mock_expenses.dart';
import '../models/expense.dart';

/// Persists expenses locally via SharedPreferences so state survives restarts
/// on both Android and Flutter Web.
class ExpenseStorageService {
  static const String _expensesKey = 'novafield_expenses_v1';
  static const String _seededKey = 'novafield_expenses_seeded_v1';

  Future<List<Expense>> loadExpenses() async {
    final prefs = await SharedPreferences.getInstance();
    final hasSeeded = prefs.getBool(_seededKey) ?? false;

    if (!hasSeeded) {
      final initial = buildMockExpenses();
      await saveExpenses(initial);
      await prefs.setBool(_seededKey, true);
      return initial;
    }

    final raw = prefs.getString(_expensesKey);
    if (raw == null || raw.isEmpty) {
      return [];
    }

    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(Expense.fromJson)
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveExpenses(List<Expense> expenses) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(expenses.map((e) => e.toJson()).toList());
    await prefs.setString(_expensesKey, encoded);
    await prefs.setBool(_seededKey, true);
  }

  Future<List<Expense>> resetToMockData() async {
    final initial = buildMockExpenses();
    await saveExpenses(initial);
    return initial;
  }

  Future<void> clearAll() async {
    await saveExpenses([]);
  }
}
