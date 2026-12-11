import 'package:flutter/material.dart';

import 'screens/expense_list_screen.dart';
import 'state/expense_controller.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = ExpenseController()..load();
  runApp(ExpenseCaptureApp(controller: controller));
}

/// Root application widget for the NovaField Expense Capture prototype.
class ExpenseCaptureApp extends StatelessWidget {
  const ExpenseCaptureApp({super.key, required this.controller});

  final ExpenseController controller;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FieldExpense • NovaField Prototype',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1B4D7A),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      home: ExpenseListScreen(controller: controller),
    );
  }
}
