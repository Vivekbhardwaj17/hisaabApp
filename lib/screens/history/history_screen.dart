import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../models/expense_model.dart';
import '../../providers/category_provider.dart';
import '../../providers/expense_provider.dart';
import '../../utils/formatters.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/expense_list_item.dart';

enum DateFilter { all, today, yesterday, week, month, year, custom }

enum SortOption { dateDesc, dateAsc, amountDesc, amountAsc }

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String _query = '';
  DateFilter _dateFilter = DateFilter.all;
  DateTimeRange? _customRange;
  String? _categoryFilter;
  String? _paymentFilter;
  SortOption _sort = SortOption.dateDesc;

  bool get _hasActiveFilters =>
      _dateFilter != DateFilter.all || _categoryFilter != null || _paymentFilter != null;

  List<ExpenseModel> _applyFilters(List<ExpenseModel> all) {
    final now = DateTime.now();
    var list = all.where((e) {
      if (_query.isNotEmpty) {
        final q = _query.toLowerCase();
        final matches = e.description.toLowerCase().contains(q) ||
            e.category.toLowerCase().contains(q) ||
            e.paymentMethod.toLowerCase().contains(q) ||
            e.amount.toString().contains(q);
        if (!matches) return false;
      }
      if (_categoryFilter != null && e.category != _categoryFilter) return false;
      if (_paymentFilter != null && e.paymentMethod != _paymentFilter) return false;

      switch (_dateFilter) {
        case DateFilter.all:
          break;
        case DateFilter.today:
          if (!_isSameDay(e.expenseDate, now)) return false;
          break;
        case DateFilter.yesterday:
          if (!_isSameDay(e.expenseDate, now.subtract(const Duration(days: 1)))) return false;
          break;
        case DateFilter.week:
          final weekAgo = now.subtract(const Duration(days: 7));
          if (e.expenseDate.isBefore(weekAgo)) return false;
          break;
        case DateFilter.month:
          if (e.expenseDate.year != now.year || e.expenseDate.month != now.month) return false;
          break;
        case DateFilter.year:
          if (e.expenseDate.year != now.year) return false;
          break;
        case DateFilter.custom:
          if (_customRange != null) {
            final start = _customRange!.start;
            final end = _customRange!.end.add(const Duration(days: 1));
            if (e.expenseDate.isBefore(start) || e.expenseDate.isAfter(end)) return false;
          }
          break;
      }
      return true;
    }).toList();

    switch (_sort) {
      case SortOption.dateDesc:
        list.sort((a, b) => b.expenseDate.compareTo(a.expenseDate));
        break;
      case SortOption.dateAsc:
        list.sort((a, b) => a.expenseDate.compareTo(b.expenseDate));
        break;
      case SortOption.amountDesc:
        list.sort((a, b) => b.amount.compareTo(a.amount));
        break;
      case SortOption.amountAsc:
        list.sort((a, b) => a.amount.compareTo(b.amount));
        break;
    }
    return list;
  }

  bool _isSameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

  Map<String, List<ExpenseModel>> _groupByDate(List<ExpenseModel> list) {
    final map = <String, List<ExpenseModel>>{};
    for (final e in list) {
      final label = Formatters.groupLabel(e.expenseDate);
      map.putIfAbsent(label, () => []).add(e);
    }
    return map;
  }

  Future<void> _openFilterSheet() async {
    final categories = context.read<CategoryProvider>().categories.map((c) => c.name).toList();
    final payments = context.read<ExpenseProvider>().expenses.map((e) => e.paymentMethod).toSet().toList();

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Filter', style: Theme.of(ctx).textTheme.titleLarge),
                    const SizedBox(height: 16),
                    Text('Date Range', style: Theme.of(ctx).textTheme.labelLarge),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: DateFilter.values.map((f) {
                        return ChoiceChip(
                          label: Text(_dateFilterLabel(f)),
                          selected: _dateFilter == f,
                          onSelected: (_) async {
                            if (f == DateFilter.custom) {
                              final range = await showDateRangePicker(
                                context: ctx,
                                firstDate: DateTime(2020),
                                lastDate: DateTime.now(),
                              );
                              if (range != null) {
                                setSheetState(() {
                                  _customRange = range;
                                  _dateFilter = f;
                                });
                              }
                            } else {
                              setSheetState(() => _dateFilter = f);
                            }
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    Text('Category', style: Theme.of(ctx).textTheme.labelLarge),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        ChoiceChip(
                          label: const Text('All'),
                          selected: _categoryFilter == null,
                          onSelected: (_) => setSheetState(() => _categoryFilter = null),
                        ),
                        ...categories.map((c) => ChoiceChip(
                              label: Text(c),
                              selected: _categoryFilter == c,
                              onSelected: (_) => setSheetState(() => _categoryFilter = c),
                            )),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text('Payment Method', style: Theme.of(ctx).textTheme.labelLarge),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        ChoiceChip(
                          label: const Text('All'),
                          selected: _paymentFilter == null,
                          onSelected: (_) => setSheetState(() => _paymentFilter = null),
                        ),
                        ...payments.map((p) => ChoiceChip(
                              label: Text(p),
                              selected: _paymentFilter == p,
                              onSelected: (_) => setSheetState(() => _paymentFilter = p),
                            )),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              setSheetState(() {
                                _dateFilter = DateFilter.all;
                                _categoryFilter = null;
                                _paymentFilter = null;
                              });
                            },
                            child: const Text('Reset'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton(
                            onPressed: () {
                              setState(() {});
                              ctx.pop();
                            },
                            child: const Text('Apply'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  String _dateFilterLabel(DateFilter f) {
    switch (f) {
      case DateFilter.all:
        return 'All';
      case DateFilter.today:
        return 'Today';
      case DateFilter.yesterday:
        return 'Yesterday';
      case DateFilter.week:
        return 'Week';
      case DateFilter.month:
        return 'Month';
      case DateFilter.year:
        return 'Year';
      case DateFilter.custom:
        return 'Custom Range';
    }
  }

  @override
  Widget build(BuildContext context) {
    final expenseProvider = context.watch<ExpenseProvider>();
    final categoryProvider = context.watch<CategoryProvider>();
    final filtered = _applyFilters(expenseProvider.expenses);
    final grouped = _groupByDate(filtered);

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: const InputDecoration(
                      hintText: 'Search expenses...',
                      prefixIcon: Icon(Icons.search),
                    ),
                    onChanged: (v) => setState(() => _query = v),
                  ),
                ),
                const SizedBox(width: 8),
                Stack(
                  children: [
                    IconButton.filledTonal(
                      onPressed: _openFilterSheet,
                      icon: const Icon(Icons.filter_list),
                    ),
                    if (_hasActiveFilters)
                      Positioned(
                        right: 6,
                        top: 6,
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 4),
                PopupMenuButton<SortOption>(
                  icon: const Icon(Icons.sort),
                  onSelected: (v) => setState(() => _sort = v),
                  itemBuilder: (ctx) => const [
                    PopupMenuItem(value: SortOption.dateDesc, child: Text('Newest first')),
                    PopupMenuItem(value: SortOption.dateAsc, child: Text('Oldest first')),
                    PopupMenuItem(value: SortOption.amountDesc, child: Text('Amount: High to Low')),
                    PopupMenuItem(value: SortOption.amountAsc, child: Text('Amount: Low to High')),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? const EmptyState(icon: Icons.search_off, title: 'No expenses found')
                : RefreshIndicator(
                    onRefresh: () => context.read<ExpenseProvider>().load(),
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                      children: grouped.entries.map((entry) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 16, bottom: 4),
                              child: Text(
                                entry.key,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w700, color: Colors.grey),
                              ),
                            ),
                            ...entry.value.map((e) => ExpenseListItem(
                                  expense: e,
                                  category: categoryProvider.byName(e.category),
                                  onTap: () => context.push('/expense/${e.id}'),
                                  onEdit: () => context.push('/add-expense', extra: e),
                                  onDelete: () async {
                                    if (e.id != null) {
                                      await context.read<ExpenseProvider>().deleteExpense(e.id!);
                                    }
                                  },
                                )),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
