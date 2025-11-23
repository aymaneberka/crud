import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PrefsService {
  static const _keyThemeMode = 'themeMode';
  static const _keySyncEnabled = 'syncEnabled';
  static const _keyRememberMe = 'rememberMe';
  static const _keyToken = 'authToken';

  final SharedPreferences prefs;

  PrefsService(this.prefs);

  Future<void> setThemeMode(ThemeMode mode) async {
    await prefs.setString(_keyThemeMode, mode.name);
  }

  ThemeMode getThemeMode() {
    final value = prefs.getString(_keyThemeMode);
    switch (value) {
      case 'dark':
        return ThemeMode.dark;
      case 'light':
        return ThemeMode.light;
      default:
        return ThemeMode.system;
    }
  }

  Future<void> setSyncEnabled(bool enabled) =>
      prefs.setBool(_keySyncEnabled, enabled);

  bool getSyncEnabled() => prefs.getBool(_keySyncEnabled) ?? true;

  Future<void> setRememberMe(bool value) =>
      prefs.setBool(_keyRememberMe, value);

  bool getRememberMe() => prefs.getBool(_keyRememberMe) ?? false;

  Future<void> saveToken(String? token) async {
    if (token == null) {
      await prefs.remove(_keyToken);
    } else {
      await prefs.setString(_keyToken, token);
    }
  }

  String? getToken() => prefs.getString(_keyToken);
}
