import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'formatters.dart';

enum BudgetStatus { safe, warning, exceeded }

class BudgetProgress {
  final double spent;
  final double limit;

  const BudgetProgress({required this.spent, required this.limit});

  double get percent => limit <= 0 ? 0 : (spent / limit).clamp(0, 2).toDouble();

  BudgetStatus get status {
    if (limit <= 0) return BudgetStatus.safe;
    final ratio = spent / limit;
    if (ratio > 1) return BudgetStatus.exceeded;
    if (ratio >= 0.7) return BudgetStatus.warning;
    return BudgetStatus.safe;
  }

  Color get color {
    switch (status) {
      case BudgetStatus.safe:
        return AppColors.budgetSafe;
      case BudgetStatus.warning:
        return AppColors.budgetWarning;
      case BudgetStatus.exceeded:
        return AppColors.budgetExceeded;
    }
  }

  double get remaining => limit - spent;

  String? exceededMessage(String periodLabel) {
    if (status != BudgetStatus.exceeded) return null;
    final over = spent - limit;
    return 'You exceeded $periodLabel budget by ${Formatters.currency(over)}';
  }
}

enum HeatLevel { none, low, medium, high, veryHigh }

class Heatmap {
  Heatmap._();

  static HeatLevel level(double spent, double dailyBudget) {
    if (spent <= 0) return HeatLevel.none;
    if (dailyBudget <= 0) return HeatLevel.medium;
    final ratio = spent / dailyBudget;
    if (ratio < 0.4) return HeatLevel.low;
    if (ratio < 0.7) return HeatLevel.medium;
    if (ratio <= 1.0) return HeatLevel.high;
    return HeatLevel.veryHigh;
  }

  static Color color(HeatLevel level) {
    switch (level) {
      case HeatLevel.none:
        return Colors.transparent;
      case HeatLevel.low:
        return AppColors.budgetSafe.withValues(alpha: 0.35);
      case HeatLevel.medium:
        return AppColors.budgetSafe;
      case HeatLevel.high:
        return AppColors.budgetWarning;
      case HeatLevel.veryHigh:
        return AppColors.budgetExceeded;
    }
  }
}
