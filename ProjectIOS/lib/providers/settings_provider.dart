import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Настройки приложения. Значения читаются из SharedPreferences,
/// который загружается в main() ещё до runApp().
class SettingsProvider extends ChangeNotifier {
  static const _notificationsKey = 'notifications';

  final SharedPreferences _prefs;
  late bool _notifications = _prefs.getBool(_notificationsKey) ?? true;

  SettingsProvider(this._prefs);

  bool get notifications => _notifications;

  void setNotifications(bool value) {
    _notifications = value;
    notifyListeners();
    _prefs.setBool(_notificationsKey, value);
  }
}
