import 'package:flutter/foundation.dart';

import '../repositories/settings_repository.dart';
import '../utils/password_hasher.dart';

class AuthProvider extends ChangeNotifier {
  final SettingsRepository _settingsRepo = SettingsRepository();

  bool _isUnlocked = false;
  bool _hasPassword = false;
  bool _autoLogin = false;
  bool _initialized = false;

  bool get isUnlocked => _isUnlocked;
  bool get hasPassword => _hasPassword;
  bool get autoLogin => _autoLogin;
  bool get initialized => _initialized;

  Future<void> init() async {
    _hasPassword = await _settingsRepo.hasPassword();
    _autoLogin = await _settingsRepo.getAutoLogin();
    if (_hasPassword && _autoLogin) {
      _isUnlocked = true;
    }
    _initialized = true;
    notifyListeners();
  }

  Future<void> setPassword(String rawPassword) async {
    await _settingsRepo.setPasswordHash(PasswordHasher.hash(rawPassword));
    _hasPassword = true;
    _isUnlocked = true;
    notifyListeners();
  }

  Future<bool> login(String rawPassword) async {
    final storedHash = await _settingsRepo.getPasswordHash();
    if (storedHash == null) return false;
    final ok = PasswordHasher.verify(rawPassword, storedHash);
    if (ok) {
      _isUnlocked = true;
      notifyListeners();
    }
    return ok;
  }

  Future<bool> changePassword(String currentPassword, String newPassword) async {
    final storedHash = await _settingsRepo.getPasswordHash();
    if (storedHash == null || !PasswordHasher.verify(currentPassword, storedHash)) {
      return false;
    }
    await _settingsRepo.setPasswordHash(PasswordHasher.hash(newPassword));
    return true;
  }

  Future<void> setAutoLogin(bool value) async {
    _autoLogin = value;
    await _settingsRepo.setAutoLogin(value);
    notifyListeners();
  }

  void lock() {
    _isUnlocked = false;
    notifyListeners();
  }
}
