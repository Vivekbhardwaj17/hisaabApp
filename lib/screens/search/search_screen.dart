import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../models/expense_model.dart';
import '../../providers/category_provider.dart';
import '../../providers/expense_provider.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/expense_list_item.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  String _query = '';

  List<ExpenseModel> _search(List<ExpenseModel> all) {
    if (_query.isEmpty) return [];
    final q = _query.toLowerCase();
    return all.where((e) {
      return e.description.toLowerCase().contains(q) ||
          e.category.toLowerCase().contains(q) ||
          e.paymentMethod.toLowerCase().contains(q) ||
          e.amount.toString().contains(q) ||
          e.notes.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final expenseProvider = context.watch<ExpenseProvider>();
    final categoryProvider = context.watch<CategoryProvider>();
    final results = _search(expenseProvider.expenses);

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Search by description, category, amount...',
            border: InputBorder.none,
          ),
          onChanged: (v) => setState(() => _query = v),
        ),
      ),
      body: SafeArea(
        child: _query.isEmpty
            ? const EmptyState(icon: Icons.search, title: 'Search your expenses')
            : results.isEmpty
                ? const EmptyState(icon: Icons.search_off, title: 'No results found')
                : ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: results.length,
                    itemBuilder: (context, i) {
                      final e = results[i];
                      return ExpenseListItem(
                        expense: e,
                        category: categoryProvider.byName(e.category),
                        slidable: false,
                        onTap: () => context.push('/expense/${e.id}'),
                      );
                    },
                  ),
      ),
    );
  }
}
