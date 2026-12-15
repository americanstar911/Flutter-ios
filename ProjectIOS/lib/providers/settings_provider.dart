import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Theme and notification settings.
class SettingsProvider extends ChangeNotifier {
  static const _notificationsKey = 'notifications';
  static const _darkModeKey = 'dark_mode';

  final SharedPreferences _prefs;

  SettingsProvider(this._prefs);

  // SharedPreferences keeps values in memory, so reading is instant.
  bool get notifications => _prefs.getBool(_notificationsKey) ?? true;
  bool get darkMode => _prefs.getBool(_darkModeKey) ?? false;
  ThemeMode get themeMode => darkMode ? ThemeMode.dark : ThemeMode.light;

  void setDarkMode(bool value) {
    _prefs.setBool(_darkModeKey, value);
    notifyListeners();
  }

  void setNotifications(bool value) {
    _prefs.setBool(_notificationsKey, value);
    notifyListeners();
  }
}
