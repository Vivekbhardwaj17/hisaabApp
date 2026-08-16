import 'package:flutter/material.dart';

import '../utils/budget_status.dart';
import '../utils/formatters.dart';

class BudgetProgressCard extends StatelessWidget {
  final String title;
  final double spent;
  final double limit;
  final String periodLabel;
  final VoidCallback? onTap;

  const BudgetProgressCard({
    super.key,
    required this.title,
    required this.spent,
    required this.limit,
    required this.periodLabel,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final progress = BudgetProgress(spent: spent, limit: limit);
    final theme = Theme.of(context);

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: progress.color.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _statusLabel(progress.status),
                      style: TextStyle(color: progress.color, fontWeight: FontWeight.w600, fontSize: 12),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                Formatters.currency(spent),
                style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                progress.remaining >= 0
                    ? 'Remaining ${Formatters.currency(progress.remaining)}'
                    : 'Over by ${Formatters.currency(-progress.remaining)}',
                style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey),
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progress.percent.clamp(0, 1),
                  minHeight: 8,
                  backgroundColor: progress.color.withValues(alpha: 0.15),
                  valueColor: AlwaysStoppedAnimation(progress.color),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _statusLabel(BudgetStatus status) {
    switch (status) {
      case BudgetStatus.safe:
        return 'On Track';
      case BudgetStatus.warning:
        return 'Warning';
      case BudgetStatus.exceeded:
        return 'Exceeded';
    }
  }
}
