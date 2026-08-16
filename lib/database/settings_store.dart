import 'package:shared_preferences/shared_preferences.dart';

class SettingsStore {
  SettingsStore._internal();
  static final SettingsStore instance = SettingsStore._internal();

  static const _keyPasswordHash = 'password_hash';
  static const _keyAutoLogin = 'auto_login';
  static const _keyDarkMode = 'dark_mode';
  static const _keyDailyBudget = 'daily_budget';
  static const _keyMonthlyBudget = 'monthly_budget';
  static const _keyYearlyBudget = 'yearly_budget';
  static const _keyDailyReminder = 'daily_reminder';
  static const _keyBudgetAlerts = 'budget_alerts';
  static const _keyMonthlyReminder = 'monthly_reminder';

  Future<SharedPreferences> get _prefs async => SharedPreferences.getInstance();

  Future<String?> getPasswordHash() async => (await _prefs).getString(_keyPasswordHash);

  Future<void> setPasswordHash(String hash) async => (await _prefs).setString(_keyPasswordHash, hash);

  Future<bool> hasPassword() async => (await getPasswordHash()) != null;

  Future<bool> getAutoLogin() async => (await _prefs).getBool(_keyAutoLogin) ?? false;

  Future<void> setAutoLogin(bool value) async => (await _prefs).setBool(_keyAutoLogin, value);

  Future<bool> getDarkMode() async => (await _prefs).getBool(_keyDarkMode) ?? false;

  Future<void> setDarkMode(bool value) async => (await _prefs).setBool(_keyDarkMode, value);

  Future<double> getDailyBudget() async => (await _prefs).getDouble(_keyDailyBudget) ?? 1000;

  Future<void> setDailyBudget(double value) async => (await _prefs).setDouble(_keyDailyBudget, value);

  Future<double> getMonthlyBudget() async => (await _prefs).getDouble(_keyMonthlyBudget) ?? 25000;

  Future<void> setMonthlyBudget(double value) async => (await _prefs).setDouble(_keyMonthlyBudget, value);

  Future<double> getYearlyBudget() async => (await _prefs).getDouble(_keyYearlyBudget) ?? 300000;

  Future<void> setYearlyBudget(double value) async => (await _prefs).setDouble(_keyYearlyBudget, value);

  Future<bool> getDailyReminder() async => (await _prefs).getBool(_keyDailyReminder) ?? false;

  Future<void> setDailyReminder(bool value) async => (await _prefs).setBool(_keyDailyReminder, value);

  Future<bool> getBudgetAlerts() async => (await _prefs).getBool(_keyBudgetAlerts) ?? true;

  Future<void> setBudgetAlerts(bool value) async => (await _prefs).setBool(_keyBudgetAlerts, value);

  Future<bool> getMonthlyReminder() async => (await _prefs).getBool(_keyMonthlyReminder) ?? false;

  Future<void> setMonthlyReminder(bool value) async => (await _prefs).setBool(_keyMonthlyReminder, value);

  Future<void> clearPassword() async => (await _prefs).remove(_keyPasswordHash);
}
