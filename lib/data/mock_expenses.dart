import '../models/expense.dart';

/// Bundled synthetic receipt options users can attach for quick testing.
class SampleReceiptOption {
  const SampleReceiptOption({
    required this.label,
    required this.assetPath,
    required this.fileName,
  });

  final String label;
  final String assetPath;
  final String fileName;
}

const List<SampleReceiptOption> sampleReceiptOptions = [
  SampleReceiptOption(
    label: 'Metro Transit Ticket (\$24.50)',
    assetPath: 'assets/receipts/receipt_transit.png',
    fileName: 'receipt_transit.png',
  ),
  SampleReceiptOption(
    label: 'Client Lunch Bistro (\$42.00)',
    assetPath: 'assets/receipts/receipt_meals.png',
    fileName: 'receipt_meals.png',
  ),
  SampleReceiptOption(
    label: 'Apex Office Supplies (\$56.90)',
    assetPath: 'assets/receipts/receipt_supplies.png',
    fileName: 'receipt_supplies.png',
  ),
];

/// Synthetic dataset for NovaField Consulting (fictional client scenario).
List<Expense> buildMockExpenses() {
  return [
    Expense(
      id: 'exp-1001',
      title: 'Metro Express Airport Rail Pass',
      amount: 24.50,
      category: ExpenseCategory.travel,
      date: DateTime(2026, 12, 9),
      notes: 'Site visit transit from Central Station to North Hub.',
      receiptAssetPath: 'assets/receipts/receipt_transit.png',
      receiptName: 'receipt_transit.png',
    ),
    Expense(
      id: 'exp-1002',
      title: 'Client Briefing Lunch - Greenleaf',
      amount: 42.00,
      category: ExpenseCategory.meals,
      date: DateTime(2026, 12, 10),
      notes: 'Working lunch with fictional client stakeholders.',
      receiptAssetPath: 'assets/receipts/receipt_meals.png',
      receiptName: 'receipt_meals.png',
    ),
    Expense(
      id: 'exp-1003',
      title: 'Field Kit Adapters & Labels',
      amount: 56.90,
      category: ExpenseCategory.supplies,
      date: DateTime(2026, 12, 10),
      notes: 'USB-C adapter and thermal labels for hardware audit.',
      receiptAssetPath: 'assets/receipts/receipt_supplies.png',
      receiptName: 'receipt_supplies.png',
    ),
    Expense(
      id: 'exp-1004',
      title: 'Overnight Regional Hotel Stay',
      amount: 118.00,
      category: ExpenseCategory.lodging,
      date: DateTime(2026, 12, 8),
      notes: 'Standard single room; paper receipt pending scan.',
    ),
  ];
}
