import '../models/expense_model.dart';

class Insights {
  final String? highestCategory;
  final double highestCategoryAmount;
  final DateTime? highestDay;
  final double highestDayAmount;
  final String? highestMonth;
  final double highestMonthAmount;
  final double averageDaily;
  final double averageMonthly;
  final ExpenseModel? biggestExpense;
  final ExpenseModel? smallestExpense;
  final int totalTransactions;
  final double averageTransactionValue;

  const Insights({
    this.highestCategory,
    this.highestCategoryAmount = 0,
    this.highestDay,
    this.highestDayAmount = 0,
    this.highestMonth,
    this.highestMonthAmount = 0,
    this.averageDaily = 0,
    this.averageMonthly = 0,
    this.biggestExpense,
    this.smallestExpense,
    this.totalTransactions = 0,
    this.averageTransactionValue = 0,
  });

  static Insights compute(List<ExpenseModel> expenses) {
    if (expenses.isEmpty) return const Insights();

    final categoryTotals = <String, double>{};
    final dayTotals = <DateTime, double>{};
    final monthTotals = <String, double>{};

    double total = 0;
    ExpenseModel biggest = expenses.first;
    ExpenseModel smallest = expenses.first;

    for (final e in expenses) {
      categoryTotals[e.category] = (categoryTotals[e.category] ?? 0) + e.amount;

      final day = DateTime(e.expenseDate.year, e.expenseDate.month, e.expenseDate.day);
      dayTotals[day] = (dayTotals[day] ?? 0) + e.amount;

      final monthKey = '${e.expenseDate.year}-${e.expenseDate.month}';
      monthTotals[monthKey] = (monthTotals[monthKey] ?? 0) + e.amount;

      total += e.amount;
      if (e.amount > biggest.amount) biggest = e;
      if (e.amount < smallest.amount) smallest = e;
    }

    String? topCategory;
    double topCategoryAmount = 0;
    categoryTotals.forEach((k, v) {
      if (v > topCategoryAmount) {
        topCategoryAmount = v;
        topCategory = k;
      }
    });

    DateTime? topDay;
    double topDayAmount = 0;
    dayTotals.forEach((k, v) {
      if (v > topDayAmount) {
        topDayAmount = v;
        topDay = k;
      }
    });

    String? topMonthKey;
    double topMonthAmount = 0;
    monthTotals.forEach((k, v) {
      if (v > topMonthAmount) {
        topMonthAmount = v;
        topMonthKey = k;
      }
    });

    String? topMonthLabel;
    if (topMonthKey != null) {
      final parts = topMonthKey!.split('-');
      const months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ];
      topMonthLabel = '${months[int.parse(parts[1]) - 1]} ${parts[0]}';
    }

    final numDays = dayTotals.keys.length;
    final numMonths = monthTotals.keys.length;

    return Insights(
      highestCategory: topCategory,
      highestCategoryAmount: topCategoryAmount,
      highestDay: topDay,
      highestDayAmount: topDayAmount,
      highestMonth: topMonthLabel,
      highestMonthAmount: topMonthAmount,
      averageDaily: numDays == 0 ? 0 : total / numDays,
      averageMonthly: numMonths == 0 ? 0 : total / numMonths,
      biggestExpense: biggest,
      smallestExpense: smallest,
      totalTransactions: expenses.length,
      averageTransactionValue: total / expenses.length,
    );
  }
}
