import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../providers/budget_provider.dart';
import '../../providers/category_provider.dart';
import '../../providers/expense_provider.dart';
import '../../widgets/budget_progress_card.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/expense_list_item.dart';
import '../../widgets/section_header.dart';

const String _userName = 'Vivek';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  @override
  Widget build(BuildContext context) {
    final expenseProvider = context.watch<ExpenseProvider>();
    final budgetProvider = context.watch<BudgetProvider>();
    final categoryProvider = context.watch<CategoryProvider>();

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: () => context.read<ExpenseProvider>().load(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '$_greeting $_userName 👋',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: () => context.push('/search'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            BudgetProgressCard(
              title: "Today's Spending",
              spent: expenseProvider.todayTotal,
              limit: budgetProvider.daily,
              periodLabel: "today's",
              onTap: () => context.push('/history'),
            ),
            const SizedBox(height: 12),
            BudgetProgressCard(
              title: 'This Month',
              spent: expenseProvider.monthTotal,
              limit: budgetProvider.monthly,
              periodLabel: "this month's",
              onTap: () => context.push('/analytics'),
            ),
            const SizedBox(height: 12),
            BudgetProgressCard(
              title: 'This Year',
              spent: expenseProvider.yearTotal,
              limit: budgetProvider.yearly,
              periodLabel: "this year's",
              onTap: () => context.push('/analytics'),
            ),
            const SizedBox(height: 8),
            SectionHeader(
              title: 'Recent Expenses',
              action: TextButton(
                onPressed: () => context.push('/history'),
                child: const Text('See all'),
              ),
            ),
            if (expenseProvider.recent.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 24),
                child: EmptyState(
                  icon: Icons.receipt_long_outlined,
                  title: 'No expenses yet',
                  subtitle: 'Tap + to record your first expense',
                ),
              )
            else
              ...expenseProvider.recent.map(
                (e) => ExpenseListItem(
                  expense: e,
                  category: categoryProvider.byName(e.category),
                  slidable: false,
                  onTap: () => context.push('/expense/${e.id}'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
