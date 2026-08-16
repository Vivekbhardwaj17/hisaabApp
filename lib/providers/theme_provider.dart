import 'package:flutter/material.dart';

import '../repositories/settings_repository.dart';

class ThemeProvider extends ChangeNotifier {
  final SettingsRepository _settingsRepo = SettingsRepository();

  ThemeMode _themeMode = ThemeMode.light;

  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;

  Future<void> init() async {
    final darkMode = await _settingsRepo.getDarkMode();
    _themeMode = darkMode ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }

  Future<void> setDarkMode(bool value) async {
    _themeMode = value ? ThemeMode.dark : ThemeMode.light;
    await _settingsRepo.setDarkMode(value);
    notifyListeners();
  }
}
