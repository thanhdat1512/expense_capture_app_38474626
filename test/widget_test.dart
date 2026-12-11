import 'dart:convert';

import 'package:expense_capture_app_38474626/main.dart';
import 'package:expense_capture_app_38474626/models/expense.dart';
import 'package:expense_capture_app_38474626/state/expense_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Expense model & persistence', () {
    test('serializes and deserializes with receipt attachment', () {
      final original = Expense(
        id: 'exp-99',
        title: 'Airport Shuttle',
        amount: 35.75,
        category: ExpenseCategory.travel,
        date: DateTime(2026, 12, 11),
        notes: 'Terminal 2 to client office',
        receiptBase64: base64Encode([137, 80, 78, 71]),
        receiptName: 'shuttle.png',
      );

      final roundTrip = Expense.fromJson(original.toJson());
      expect(roundTrip.id, original.id);
      expect(roundTrip.title, original.title);
      expect(roundTrip.amount, original.amount);
      expect(roundTrip.category, original.category);
      expect(roundTrip.notes, original.notes);
      expect(roundTrip.hasReceipt, isTrue);
      expect(roundTrip.decodeReceiptBytes(), equals([137, 80, 78, 71]));
    });

    test('saved expenses survive simulated app restart', () async {
      final controller1 = ExpenseController();
      await controller1.load();
      final initialCount = controller1.allExpenses.length;

      final added = Expense(
        id: 'exp-restart-check',
        title: 'Persistent Dinner',
        amount: 64.20,
        category: ExpenseCategory.meals,
        date: DateTime(2026, 12, 11),
        receiptAssetPath: 'assets/receipts/receipt_meals.png',
        receiptName: 'receipt_meals.png',
      );
      await controller1.addExpense(added);

      // Simulate cold restart with a brand-new controller instance.
      final controller2 = ExpenseController();
      await controller2.load();

      expect(controller2.allExpenses.length, initialCount + 1);
      final restored = controller2.allExpenses.firstWhere(
        (e) => e.id == 'exp-restart-check',
      );
      expect(restored.title, 'Persistent Dinner');
      expect(restored.amount, 64.20);
      expect(restored.receiptName, 'receipt_meals.png');
    });
  });

  group('UI workflow, validation, empty state, and responsiveness', () {
    testWidgets('validates empty/invalid form inputs and saves valid expense', (
      tester,
    ) async {
      final controller = ExpenseController();
      await controller.load();

      await tester.pumpWidget(ExpenseCaptureApp(controller: controller));
      await tester.pumpAndSettle();

      // Open New Expense form.
      await tester.tap(find.byKey(const Key('add_expense_fab')));
      await tester.pumpAndSettle();

      // Submit empty form -> expect validation errors.
      await tester.ensureVisible(find.byKey(const Key('save_expense_button')));
      await tester.tap(find.byKey(const Key('save_expense_button')));
      await tester.pumpAndSettle();

      expect(find.text('Please enter an expense title'), findsOneWidget);
      expect(find.text('Please enter an amount'), findsOneWidget);

      // Enter invalid negative amount.
      await tester.enterText(
        find.byKey(const Key('title_field')),
        'Site Parking Fee',
      );
      await tester.enterText(find.byKey(const Key('amount_field')), '-10');
      await tester.ensureVisible(find.byKey(const Key('save_expense_button')));
      await tester.tap(find.byKey(const Key('save_expense_button')));
      await tester.pumpAndSettle();

      expect(find.text('Amount must be greater than 0'), findsOneWidget);

      // Enter valid amount and save.
      await tester.enterText(find.byKey(const Key('amount_field')), '15.50');
      await tester.ensureVisible(find.byKey(const Key('save_expense_button')));
      await tester.tap(find.byKey(const Key('save_expense_button')));
      await tester.pumpAndSettle();

      expect(find.text('Site Parking Fee'), findsAtLeastNWidgets(1));
    });

    testWidgets('shows empty state when all expenses are cleared', (
      tester,
    ) async {
      final controller = ExpenseController();
      await controller.load();
      await controller.clearAll();

      await tester.pumpWidget(ExpenseCaptureApp(controller: controller));
      await tester.pumpAndSettle();

      expect(find.text('No expenses captured yet'), findsOneWidget);
      expect(find.text('Load Demo Data'), findsOneWidget);
    });

    testWidgets('renders without overflow on small 320x568 screen', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final controller = ExpenseController();
      await controller.load();

      await tester.pumpWidget(ExpenseCaptureApp(controller: controller));
      await tester.pumpAndSettle();

      // Any layout overflow throws an uncaught FlutterError automatically.
      expect(find.text('FieldExpense'), findsOneWidget);
    });
  });
}
