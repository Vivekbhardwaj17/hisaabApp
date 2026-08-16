import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/category_provider.dart';
import '../../providers/expense_provider.dart';
import '../../utils/formatters.dart';
import '../../utils/insights.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/section_header.dart';

const _monthLabels = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  bool _monthView = true;

  @override
  Widget build(BuildContext context) {
    final expenseProvider = context.watch<ExpenseProvider>();
    final categoryProvider = context.watch<CategoryProvider>();
    final now = DateTime.now();

    if (expenseProvider.expenses.isEmpty) {
      return const SafeArea(
        child: EmptyState(icon: Icons.pie_chart_outline, title: 'No data yet', subtitle: 'Add expenses to see analytics'),
      );
    }

    final periodExpenses = _monthView
        ? expenseProvider.inMonth(now.year, now.month)
        : expenseProvider.inYear(now.year);
    final categoryTotals = expenseProvider.categoryTotals(periodExpenses);
    final monthlyTotals = expenseProvider.monthlyTotalsForYear(now.year);
    final dailyTotals = expenseProvider.dailyTotalsForMonth(now.year, now.month);
    final insights = Insights.compute(expenseProvider.expenses);

    final sortedDays = dailyTotals.keys.toList()..sort();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
        children: [
          Text('Analytics', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: true, label: Text('This Month')),
              ButtonSegment(value: false, label: Text('This Year')),
            ],
            selected: {_monthView},
            onSelectionChanged: (v) => setState(() => _monthView = v.first),
          ),
          const SizedBox(height: 20),
          const SectionHeader(title: 'Category Breakdown'),
          if (categoryTotals.isEmpty)
            const Padding(padding: EdgeInsets.all(16), child: Text('No expenses in this period'))
          else
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    SizedBox(
                      height: 220,
                      child: PieChart(
                        PieChartData(
                          sectionsSpace: 2,
                          centerSpaceRadius: 48,
                          sections: categoryTotals.entries.map((entry) {
                            final cat = categoryProvider.byName(entry.key);
                            return PieChartSectionData(
                              value: entry.value,
                              color: cat?.colorValue ?? Colors.grey,
                              title: '',
                              radius: 54,
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 12,
                      runSpacing: 8,
                      children: categoryTotals.entries.map((entry) {
                        final cat = categoryProvider.byName(entry.key);
                        return Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: cat?.colorValue ?? Colors.grey,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text('${entry.key} · ${Formatters.currency(entry.value)}', style: const TextStyle(fontSize: 12)),
                          ],
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 24),
          SectionHeader(title: 'Daily Spending (${Formatters.monthYear(now)})'),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 20, 16, 8),
              child: SizedBox(
                height: 180,
                child: sortedDays.isEmpty
                    ? const Center(child: Text('No data'))
                    : LineChart(
                        LineChartData(
                          gridData: const FlGridData(show: false),
                          borderData: FlBorderData(show: false),
                          titlesData: const FlTitlesData(
                            topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          ),
                          lineBarsData: [
                            LineChartBarData(
                              spots: sortedDays
                                  .map((d) => FlSpot(d.day.toDouble(), dailyTotals[d] ?? 0))
                                  .toList(),
                              isCurved: true,
                              color: Theme.of(context).colorScheme.primary,
                              barWidth: 3,
                              dotData: const FlDotData(show: false),
                              belowBarData: BarAreaData(
                                show: true,
                                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          SectionHeader(title: 'Yearly Summary (${now.year})'),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 20, 16, 8),
              child: SizedBox(
                height: 200,
                child: BarChart(
                  BarChartData(
                    gridData: const FlGridData(show: false),
                    borderData: FlBorderData(show: false),
                    titlesData: FlTitlesData(
                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, meta) {
                            final i = value.toInt();
                            if (i < 0 || i > 11) return const SizedBox.shrink();
                            return Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(_monthLabels[i], style: const TextStyle(fontSize: 10)),
                            );
                          },
                        ),
                      ),
                    ),
                    barGroups: List.generate(12, (i) {
                      final month = i + 1;
                      return BarChartGroupData(
                        x: i,
                        barRods: [
                          BarChartRodData(
                            toY: monthlyTotals[month] ?? 0,
                            color: Theme.of(context).colorScheme.primary,
                            width: 14,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ],
                      );
                    }),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          const SectionHeader(title: 'Insights'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _insightRow('Highest spending category', insights.highestCategory ?? '—'),
                  _insightRow(
                      'Highest spending day', insights.highestDay != null ? Formatters.dayMonthYear(insights.highestDay!) : '—'),
                  _insightRow('Highest spending month', insights.highestMonth ?? '—'),
                  _insightRow('Average daily spending', Formatters.currency(insights.averageDaily)),
                  _insightRow('Average monthly spending', Formatters.currency(insights.averageMonthly)),
                  _insightRow(
                      'Biggest expense',
                      insights.biggestExpense != null
                          ? Formatters.currency(insights.biggestExpense!.amount)
                          : '—'),
                  _insightRow(
                      'Smallest expense',
                      insights.smallestExpense != null
                          ? Formatters.currency(insights.smallestExpense!.amount)
                          : '—'),
                  _insightRow('Total transactions', '${insights.totalTransactions}'),
                  _insightRow('Average transaction value', Formatters.currency(insights.averageTransactionValue)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _insightRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(label, style: const TextStyle(color: Colors.grey))),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
