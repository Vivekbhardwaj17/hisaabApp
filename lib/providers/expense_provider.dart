import 'package:flutter/material.dart';

import '../models/expense_model.dart';
import '../repositories/expense_repository.dart';

class ExpenseProvider extends ChangeNotifier {
  final ExpenseRepository _repo = ExpenseRepository();

  List<ExpenseModel> _expenses = [];
  bool _loading = true;

  List<ExpenseModel> get expenses => _expenses;
  bool get loading => _loading;

  Future<void> load() async {
    _loading = true;
    notifyListeners();
    _expenses = await _repo.getAll();
    _loading = false;
    notifyListeners();
  }

  Future<void> addExpense(ExpenseModel expense) async {
    await _repo.add(expense);
    await load();
  }

  Future<void> updateExpense(ExpenseModel expense) async {
    await _repo.update(expense);
    await load();
  }

  Future<void> deleteExpense(int id) async {
    await _repo.delete(id);
    await load();
  }

  Future<void> duplicateExpense(ExpenseModel expense) async {
    final copy = expense.copyWith(
      id: null,
      expenseDate: DateTime.now(),
      createdAt: DateTime.now(),
    );
    await addExpense(copy);
  }

  Future<void> restoreAll(List<ExpenseModel> expenses) async {
    await _repo.replaceAll(expenses);
    await load();
  }

  bool _isSameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

  List<ExpenseModel> onDate(DateTime date) => _expenses.where((e) => _isSameDay(e.expenseDate, date)).toList();

  List<ExpenseModel> inMonth(int year, int month) =>
      _expenses.where((e) => e.expenseDate.year == year && e.expenseDate.month == month).toList();

  List<ExpenseModel> inYear(int year) => _expenses.where((e) => e.expenseDate.year == year).toList();

  double totalOf(List<ExpenseModel> list) => list.fold(0.0, (sum, e) => sum + e.amount);

  double get todayTotal => totalOf(onDate(DateTime.now()));

  double get monthTotal {
    final now = DateTime.now();
    return totalOf(inMonth(now.year, now.month));
  }

  double get yearTotal => totalOf(inYear(DateTime.now().year));

  List<ExpenseModel> get recent {
    final sorted = [..._expenses]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return sorted.take(5).toList();
  }

  Map<String, double> categoryTotals(List<ExpenseModel> list) {
    final map = <String, double>{};
    for (final e in list) {
      map[e.category] = (map[e.category] ?? 0) + e.amount;
    }
    return map;
  }

  Map<DateTime, double> dailyTotalsForMonth(int year, int month) {
    final map = <DateTime, double>{};
    for (final e in inMonth(year, month)) {
      final day = DateTime(e.expenseDate.year, e.expenseDate.month, e.expenseDate.day);
      map[day] = (map[day] ?? 0) + e.amount;
    }
    return map;
  }

  Map<int, double> monthlyTotalsForYear(int year) {
    final map = <int, double>{};
    for (final e in inYear(year)) {
      map[e.expenseDate.month] = (map[e.expenseDate.month] ?? 0) + e.amount;
    }
    return map;
  }
}
