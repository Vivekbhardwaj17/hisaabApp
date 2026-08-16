import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/budget_provider.dart';
import '../../providers/category_provider.dart';
import '../../providers/expense_provider.dart';
import '../../utils/budget_status.dart';
import '../../utils/formatters.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/expense_list_item.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);

  void _showDayDetail(DateTime day) {
    final expenses = context.read<ExpenseProvider>().onDate(day);
    final categoryProvider = context.read<CategoryProvider>();
    final total = expenses.fold(0.0, (sum, e) => sum + e.amount);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.55,
          minChildSize: 0.3,
          maxChildSize: 0.9,
          expand: false,
          builder: (ctx, scrollController) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(Formatters.fullDate(day), style: Theme.of(ctx).textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    'Total ${Formatters.currency(total)}',
                    style: Theme.of(ctx).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: expenses.isEmpty
                        ? const EmptyState(icon: Icons.event_busy, title: 'No expenses on this day')
                        : ListView(
                            controller: scrollController,
                            children: expenses
                                .map((e) => ExpenseListItem(
                                      expense: e,
                                      category: categoryProvider.byName(e.category),
                                      slidable: false,
                                    ))
                                .toList(),
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final expenseProvider = context.watch<ExpenseProvider>();
    final dailyBudget = context.watch<BudgetProvider>().daily;
    final dailyTotals = expenseProvider.dailyTotalsForMonth(_month.year, _month.month);

    final firstDayOfMonth = DateTime(_month.year, _month.month, 1);
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final leadingEmpty = firstDayOfMonth.weekday % 7;

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed: () => setState(() => _month = DateTime(_month.year, _month.month - 1)),
                ),
                Text(Formatters.monthYear(_month), style: Theme.of(context).textTheme.titleLarge),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  onPressed: () => setState(() => _month = DateTime(_month.year, _month.month + 1)),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: ['S', 'M', 'T', 'W', 'T', 'F', 'S']
                  .map((d) => Expanded(
                        child: Center(
                          child: Text(d, style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w600)),
                        ),
                      ))
                  .toList(),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: GridView.builder(
                itemCount: leadingEmpty + daysInMonth,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7),
                itemBuilder: (context, index) {
                  if (index < leadingEmpty) return const SizedBox.shrink();
                  final day = index - leadingEmpty + 1;
                  final date = DateTime(_month.year, _month.month, day);
                  final spent = dailyTotals[date] ?? 0.0;
                  final level = Heatmap.level(spent, dailyBudget);
                  final isToday = _isSameDay(date, DateTime.now());

                  return Padding(
                    padding: const EdgeInsets.all(3),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => _showDayDetail(date),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Heatmap.color(level).withValues(alpha: level == HeatLevel.none ? 1 : 0.85),
                          borderRadius: BorderRadius.circular(12),
                          border: isToday ? Border.all(color: Theme.of(context).colorScheme.primary, width: 2) : null,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '$day',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: level == HeatLevel.none ? null : Colors.white,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Wrap(
              spacing: 16,
              alignment: WrapAlignment.center,
              children: [
                _legendDot(Heatmap.color(HeatLevel.low), 'Low'),
                _legendDot(Heatmap.color(HeatLevel.medium), 'Medium'),
                _legendDot(Heatmap.color(HeatLevel.high), 'High'),
                _legendDot(Heatmap.color(HeatLevel.veryHigh), 'Very High'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

  Widget _legendDot(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }
}
