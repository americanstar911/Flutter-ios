import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Настройки приложения. Значения читаются из SharedPreferences,
/// который загружается в main() ещё до runApp().
class SettingsProvider extends ChangeNotifier {
  static const _notificationsKey = 'notifications';
  static const _darkModeKey = 'dark_mode';

  final SharedPreferences _prefs;
  late bool _notifications = _prefs.getBool(_notificationsKey) ?? true;
  late bool _darkMode = _prefs.getBool(_darkModeKey) ?? false;

  SettingsProvider(this._prefs);

  bool get notifications => _notifications;
  bool get darkMode => _darkMode;
  ThemeMode get themeMode => _darkMode ? ThemeMode.dark : ThemeMode.light;

  void setDarkMode(bool value) {
    _darkMode = value;
    notifyListeners();
    _prefs.setBool(_darkModeKey, value);
  }

  void setNotifications(bool value) {
    _notifications = value;
    notifyListeners();
    _prefs.setBool(_notificationsKey, value);
  }
}
