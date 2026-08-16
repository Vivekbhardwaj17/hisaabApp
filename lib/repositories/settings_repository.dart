import '../database/settings_store.dart';

class SettingsRepository {
  final SettingsStore _store = SettingsStore.instance;

  Future<String?> getPasswordHash() => _store.getPasswordHash();
  Future<void> setPasswordHash(String hash) => _store.setPasswordHash(hash);
  Future<bool> hasPassword() => _store.hasPassword();
  Future<void> clearPassword() => _store.clearPassword();

  Future<bool> getAutoLogin() => _store.getAutoLogin();
  Future<void> setAutoLogin(bool value) => _store.setAutoLogin(value);

  Future<bool> getDarkMode() => _store.getDarkMode();
  Future<void> setDarkMode(bool value) => _store.setDarkMode(value);

  Future<double> getDailyBudget() => _store.getDailyBudget();
  Future<void> setDailyBudget(double value) => _store.setDailyBudget(value);

  Future<double> getMonthlyBudget() => _store.getMonthlyBudget();
  Future<void> setMonthlyBudget(double value) => _store.setMonthlyBudget(value);

  Future<double> getYearlyBudget() => _store.getYearlyBudget();
  Future<void> setYearlyBudget(double value) => _store.setYearlyBudget(value);

  Future<bool> getDailyReminder() => _store.getDailyReminder();
  Future<void> setDailyReminder(bool value) => _store.setDailyReminder(value);

  Future<bool> getBudgetAlerts() => _store.getBudgetAlerts();
  Future<void> setBudgetAlerts(bool value) => _store.setBudgetAlerts(value);

  Future<bool> getMonthlyReminder() => _store.getMonthlyReminder();
  Future<void> setMonthlyReminder(bool value) => _store.setMonthlyReminder(value);
}
