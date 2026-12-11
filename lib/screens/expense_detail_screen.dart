import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/expense.dart';
import '../state/expense_controller.dart';
import '../widgets/receipt_preview.dart';
import 'expense_form_screen.dart';

/// Standalone detail screen for narrow/mobile layouts.
class ExpenseDetailScreen extends StatelessWidget {
  const ExpenseDetailScreen({
    super.key,
    required this.controller,
    required this.expenseId,
  });

  final ExpenseController controller;
  final String expenseId;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final expense = controller.allExpenses
            .where((e) => e.id == expenseId)
            .firstOrNull;

        if (expense == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Expense Detail')),
            body: const Center(child: Text('Expense not found.')),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Expense Detail'),
            actions: [
              IconButton(
                tooltip: 'Edit expense',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => _openEdit(context, expense),
              ),
              IconButton(
                tooltip: 'Delete expense',
                icon: const Icon(Icons.delete_outline_rounded),
                onPressed: () => _confirmDelete(context, expense, popAfter: true),
              ),
            ],
          ),
          body: ExpenseDetailContent(
            expense: expense,
            onEdit: () => _openEdit(context, expense),
            onDelete: () => _confirmDelete(context, expense, popAfter: true),
          ),
        );
      },
    );
  }

  Future<void> _openEdit(BuildContext context, Expense expense) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ExpenseFormScreen(
          controller: controller,
          existingExpense: expense,
        ),
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    Expense expense, {
    required bool popAfter,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete expense?'),
        content: Text('Remove "${expense.title}" from local storage?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await controller.deleteExpense(expense.id);
      if (popAfter && context.mounted) {
        Navigator.of(context).pop();
      }
    }
  }
}

/// Reusable detail body used both in [ExpenseDetailScreen] and Tablet/Web split pane.
class ExpenseDetailContent extends StatelessWidget {
  const ExpenseDetailContent({
    super.key,
    required this.expense,
    this.onEdit,
    this.onDelete,
    this.showActionButtons = false,
  });

  final Expense expense;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final bool showActionButtons;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currency = NumberFormat.currency(symbol: '\$', decimalDigits: 2);
    final dateStr = DateFormat.yMMMEd().format(expense.date);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: expense.category.color.withValues(alpha: 0.15),
                child: Icon(
                  expense.category.icon,
                  color: expense.category.color,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      expense.title,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${expense.category.label} • $dateStr',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: theme.colorScheme.outlineVariant),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Amount',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  currency.format(expense.amount),
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
                if (expense.notes.isNotEmpty) ...[
                  const Divider(height: 24),
                  Text(
                    'Notes',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(expense.notes, style: theme.textTheme.bodyMedium),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Local Receipt Attachment',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (expense.receiptName != null && expense.receiptName!.isNotEmpty)
                Flexible(
                  child: Text(
                    expense.receiptName!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          ReceiptPreviewBox(
            receiptBase64: expense.receiptBase64,
            receiptAssetPath: expense.receiptAssetPath,
            receiptName: expense.receiptName,
            height: 280,
          ),
          if (showActionButtons) ...[
            const SizedBox(height: 20),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                if (onEdit != null)
                  FilledButton.icon(
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Edit Expense'),
                  ),
                if (onDelete != null)
                  OutlinedButton.icon(
                    onPressed: onDelete,
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      color: theme.colorScheme.error,
                    ),
                    label: Text(
                      'Delete',
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
