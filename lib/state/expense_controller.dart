import 'package:flutter/foundation.dart';

import '../models/expense.dart';
import '../services/expense_storage_service.dart';

/// Manages expense state, filtering, selection, and local persistence.
class ExpenseController extends ChangeNotifier {
  ExpenseController({ExpenseStorageService? storage})
      : _storage = storage ?? ExpenseStorageService();

  final ExpenseStorageService _storage;

  List<Expense> _expenses = [];
  ExpenseCategory? _selectedCategory;
  String? _selectedExpenseId;
  bool _isLoading = true;

  bool get isLoading => _isLoading;
  ExpenseCategory? get selectedCategory => _selectedCategory;
  List<Expense> get allExpenses => List.unmodifiable(_expenses);

  List<Expense> get filteredExpenses {
    final list = _selectedCategory == null
        ? _expenses
        : _expenses.where((e) => e.category == _selectedCategory).toList();
    final sorted = List<Expense>.from(list)
      ..sort((a, b) => b.date.compareTo(a.date));
    return sorted;
  }

  Expense? get selectedExpense {
    if (_selectedExpenseId == null) return null;
    for (final e in _expenses) {
      if (e.id == _selectedExpenseId) return e;
    }
    return null;
  }

  double get totalAmount =>
      filteredExpenses.fold<double>(0, (sum, e) => sum + e.amount);

  int get receiptCount =>
      filteredExpenses.where((e) => e.hasReceipt).length;

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();
    _expenses = await _storage.loadExpenses();
    if (_expenses.isNotEmpty && _selectedExpenseId == null) {
      _selectedExpenseId = filteredExpenses.first.id;
    }
    _isLoading = false;
    notifyListeners();
  }

  void setCategoryFilter(ExpenseCategory? category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void selectExpense(String? id) {
    _selectedExpenseId = id;
    notifyListeners();
  }

  Future<void> addExpense(Expense expense) async {
    _expenses = [expense, ..._expenses];
    _selectedExpenseId = expense.id;
    notifyListeners();
    await _storage.saveExpenses(_expenses);
  }

  Future<void> updateExpense(Expense updated) async {
    _expenses = _expenses
        .map((e) => e.id == updated.id ? updated : e)
        .toList();
    _selectedExpenseId = updated.id;
    notifyListeners();
    await _storage.saveExpenses(_expenses);
  }

  Future<void> deleteExpense(String id) async {
    _expenses = _expenses.where((e) => e.id != id).toList();
    if (_selectedExpenseId == id) {
      _selectedExpenseId = filteredExpenses.isNotEmpty
          ? filteredExpenses.first.id
          : null;
    }
    notifyListeners();
    await _storage.saveExpenses(_expenses);
  }

  Future<void> resetToMockData() async {
    _selectedCategory = null;
    _expenses = await _storage.resetToMockData();
    _selectedExpenseId = filteredExpenses.isNotEmpty
        ? filteredExpenses.first.id
        : null;
    notifyListeners();
  }

  Future<void> clearAll() async {
    _selectedCategory = null;
    _expenses = [];
    _selectedExpenseId = null;
    notifyListeners();
    await _storage.clearAll();
  }
}
