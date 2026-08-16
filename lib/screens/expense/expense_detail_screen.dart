import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../models/expense_model.dart';
import '../../providers/category_provider.dart';
import '../../providers/expense_provider.dart';
import '../../utils/formatters.dart';
import '../../utils/location_helper.dart';

class ExpenseDetailScreen extends StatelessWidget {
  final ExpenseModel expense;

  const ExpenseDetailScreen({super.key, required this.expense});

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Expense'),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(onPressed: () => ctx.pop(false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => ctx.pop(true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed == true && expense.id != null && context.mounted) {
      await context.read<ExpenseProvider>().deleteExpense(expense.id!);
      if (context.mounted) context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final category = context.watch<CategoryProvider>().byName(expense.category);
    final color = category?.colorValue ?? Colors.grey;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Expense Detail'),
        actions: [
          IconButton(
            icon: const Icon(Icons.copy_outlined),
            tooltip: 'Duplicate',
            onPressed: () async {
              await context.read<ExpenseProvider>().duplicateExpense(expense);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Expense duplicated')),
                );
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Delete',
            onPressed: () => _confirmDelete(context),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Center(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 32,
                    backgroundColor: color.withValues(alpha: 0.15),
                    child: Icon(category?.iconData ?? Icons.category_outlined, color: color, size: 30),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    Formatters.currencyPrecise(expense.amount),
                    style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                  ),
                  Text(expense.category, style: const TextStyle(color: Colors.grey)),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _row('Description', expense.description.isEmpty ? '—' : expense.description),
                    const Divider(),
                    _row('Category', expense.category),
                    const Divider(),
                    _row('Payment Method', expense.paymentMethod),
                    const Divider(),
                    _row('Date', Formatters.fullDate(expense.expenseDate)),
                    const Divider(),
                    _row('Created', '${Formatters.dayMonthYear(expense.createdAt)} · ${Formatters.time(expense.createdAt)}'),
                    if (expense.notes.isNotEmpty) ...[
                      const Divider(),
                      _row('Notes', expense.notes),
                    ],
                    if (expense.hasLocation) ...[
                      const Divider(),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Location', style: TextStyle(color: Colors.grey)),
                            TextButton.icon(
                              onPressed: () => LocationHelper.openInMaps(context, expense.lat!, expense.lng!),
                              icon: const Icon(Icons.map_outlined, size: 18),
                              label: const Text('View on Map'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: () => context.push('/add-expense', extra: expense),
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Edit Expense'),
              style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Flexible(
            child: Text(value, textAlign: TextAlign.right, style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}
