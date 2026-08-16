import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';

import '../models/category_model.dart';
import '../models/expense_model.dart';
import '../utils/formatters.dart';

class ExpenseListItem extends StatelessWidget {
  final ExpenseModel expense;
  final CategoryModel? category;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final bool slidable;

  const ExpenseListItem({
    super.key,
    required this.expense,
    this.category,
    this.onTap,
    this.onEdit,
    this.onDelete,
    this.slidable = true,
  });

  @override
  Widget build(BuildContext context) {
    final color = category?.colorValue ?? Colors.grey;
    final icon = category?.iconData ?? Icons.category_outlined;

    final tile = Card(
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.15),
          child: Icon(icon, color: color, size: 20),
        ),
        title: Text(
          expense.description.isEmpty ? expense.category : expense.description,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text('${expense.category} · ${expense.paymentMethod}'),
        trailing: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              Formatters.currency(expense.amount),
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            Text(
              Formatters.time(expense.expenseDate),
              style: const TextStyle(fontSize: 11, color: Colors.grey),
            ),
          ],
        ),
      ),
    );

    if (!slidable) return Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: tile);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Slidable(
        startActionPane: ActionPane(
          motion: const ScrollMotion(),
          extentRatio: 0.25,
          children: [
            SlidableAction(
              onPressed: (_) => onEdit?.call(),
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              icon: Icons.edit,
              label: 'Edit',
              borderRadius: BorderRadius.circular(16),
            ),
          ],
        ),
        endActionPane: ActionPane(
          motion: const ScrollMotion(),
          extentRatio: 0.25,
          children: [
            SlidableAction(
              onPressed: (_) => onDelete?.call(),
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              icon: Icons.delete,
              label: 'Delete',
              borderRadius: BorderRadius.circular(16),
            ),
          ],
        ),
        child: tile,
      ),
    );
  }
}
