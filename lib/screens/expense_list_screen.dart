import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/expense.dart';
import '../state/expense_controller.dart';
import '../widgets/expense_summary_card.dart';
import 'expense_detail_screen.dart';
import 'expense_form_screen.dart';

/// Main dashboard displaying captured expenses, category filters,
/// empty states, and a responsive master-detail layout on wider screens.
class ExpenseListScreen extends StatelessWidget {
  const ExpenseListScreen({super.key, required this.controller});

  final ExpenseController controller;

  static const double _wideBreakpoint = 720;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= _wideBreakpoint;
            return Scaffold(
              appBar: AppBar(
                title: const Text('FieldExpense'),
                actions: [
                  PopupMenuButton<String>(
                    tooltip: 'Demo options',
                    onSelected: (value) async {
                      if (value == 'reset') {
                        await controller.resetToMockData();
                      } else if (value == 'clear') {
                        await controller.clearAll();
                      }
                    },
                    itemBuilder: (ctx) => const [
                      PopupMenuItem(
                        value: 'reset',
                        child: Text('Reset Demo Data'),
                      ),
                      PopupMenuItem(
                        value: 'clear',
                        child: Text('Clear All Expenses'),
                      ),
                    ],
                  ),
                ],
              ),
              floatingActionButton: FloatingActionButton.extended(
                key: const Key('add_expense_fab'),
                onPressed: () => _openForm(context),
                icon: const Icon(Icons.add_rounded),
                label: const Text('New Expense'),
              ),
              body: controller.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : isWide
                      ? _buildWideLayout(context)
                      : _buildListColumn(context, isWide: false),
            );
          },
        );
      },
    );
  }

  Widget _buildWideLayout(BuildContext context) {
    final selected = controller.selectedExpense;
    return Row(
      children: [
        SizedBox(
          width: 400,
          child: _buildListColumn(context, isWide: true),
        ),
        const VerticalDivider(width: 1),
        Expanded(
          child: selected == null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.receipt_long_outlined,
                        size: 48,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Select an expense to inspect details and receipt',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ],
                  ),
                )
              : ExpenseDetailContent(
                  expense: selected,
                  showActionButtons: true,
                  onEdit: () => _openForm(context, existing: selected),
                  onDelete: () => _confirmDelete(context, selected),
                ),
        ),
      ],
    );
  }

  Widget _buildListColumn(BuildContext context, {required bool isWide}) {
    final expenses = controller.filteredExpenses;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: ExpenseSummaryCard(
            totalAmount: controller.totalAmount,
            expenseCount: expenses.length,
            receiptCount: controller.receiptCount,
            filterLabel: controller.selectedCategory?.label,
          ),
        ),
        _buildCategoryChips(context),
        const SizedBox(height: 4),
        Expanded(
          child: expenses.isEmpty
              ? _buildEmptyState(context)
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                  itemCount: expenses.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final expense = expenses[index];
                    final isSelected =
                        isWide && controller.selectedExpense?.id == expense.id;
                    return _ExpenseTile(
                      expense: expense,
                      isSelected: isSelected,
                      onTap: () {
                        if (isWide) {
                          controller.selectExpense(expense.id);
                        } else {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => ExpenseDetailScreen(
                                controller: controller,
                                expenseId: expense.id,
                              ),
                            ),
                          );
                        }
                      },
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildCategoryChips(BuildContext context) {
    return SizedBox(
      height: 46,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: const Text('All'),
              selected: controller.selectedCategory == null,
              onSelected: (_) => controller.setCategoryFilter(null),
            ),
          ),
          ...ExpenseCategory.values.map((cat) {
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                avatar: Icon(cat.icon, size: 16, color: cat.color),
                label: Text(cat.label),
                selected: controller.selectedCategory == cat,
                onSelected: (selected) {
                  controller.setCategoryFilter(selected ? cat : null);
                },
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);
    final isFiltered = controller.selectedCategory != null;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isFiltered
                  ? Icons.filter_alt_off_outlined
                  : Icons.receipt_long_outlined,
              size: 56,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 12),
            Text(
              isFiltered
                  ? 'No expenses in this category'
                  : 'No expenses captured yet',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              isFiltered
                  ? 'Try clearing the filter or adding a new expense.'
                  : 'Tap "New Expense" to log an expense and attach a local receipt.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                if (isFiltered)
                  OutlinedButton(
                    onPressed: () => controller.setCategoryFilter(null),
                    child: const Text('Clear Filter'),
                  )
                else ...[
                  FilledButton.icon(
                    onPressed: () => _openForm(context),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Add Expense'),
                  ),
                  OutlinedButton.icon(
                    onPressed: controller.resetToMockData,
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Load Demo Data'),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openForm(BuildContext context, {Expense? existing}) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ExpenseFormScreen(
          controller: controller,
          existingExpense: existing,
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, Expense expense) async {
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
    }
  }
}

class _ExpenseTile extends StatelessWidget {
  const _ExpenseTile({
    required this.expense,
    required this.isSelected,
    required this.onTap,
  });

  final Expense expense;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currency = NumberFormat.currency(symbol: '\$', decimalDigits: 2);
    final dateStr = DateFormat.MMMd().format(expense.date);

    return Card(
      elevation: 0,
      color: isSelected
          ? theme.colorScheme.secondaryContainer
          : theme.colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isSelected
              ? theme.colorScheme.primary
              : theme.colorScheme.outlineVariant,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: expense.category.color.withValues(alpha: 0.14),
                child: Icon(
                  expense.category.icon,
                  color: expense.category.color,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      expense.title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            '${expense.category.label} • $dateStr',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (expense.hasReceipt) ...[
                          const SizedBox(width: 6),
                          Icon(
                            Icons.attachment_rounded,
                            size: 14,
                            color: theme.colorScheme.primary,
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                currency.format(expense.amount),
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
