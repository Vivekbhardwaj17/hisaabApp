import 'package:flutter/material.dart';

import '../repositories/settings_repository.dart';

class BudgetProvider extends ChangeNotifier {
  final SettingsRepository _repo = SettingsRepository();

  double _daily = 1000;
  double _monthly = 25000;
  double _yearly = 300000;
  bool _loading = true;

  double get daily => _daily;
  double get monthly => _monthly;
  double get yearly => _yearly;
  bool get loading => _loading;

  Future<void> load() async {
    _loading = true;
    notifyListeners();
    _daily = await _repo.getDailyBudget();
    _monthly = await _repo.getMonthlyBudget();
    _yearly = await _repo.getYearlyBudget();
    _loading = false;
    notifyListeners();
  }

  Future<void> setDaily(double value) async {
    _daily = value;
    await _repo.setDailyBudget(value);
    notifyListeners();
  }

  Future<void> setMonthly(double value) async {
    _monthly = value;
    await _repo.setMonthlyBudget(value);
    notifyListeners();
  }

  Future<void> setYearly(double value) async {
    _yearly = value;
    await _repo.setYearlyBudget(value);
    notifyListeners();
  }
}
