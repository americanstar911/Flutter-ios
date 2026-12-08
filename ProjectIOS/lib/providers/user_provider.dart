import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Профиль пользователя и сохранённые данные доставки.
class UserProvider extends ChangeNotifier {
  final SharedPreferences _prefs;

  UserProvider(this._prefs);

  bool get isRegistered => _prefs.getBool('registration_complete') ?? false;
  String get name => _prefs.getString('profile_name') ?? 'Guest';
  String get email => _prefs.getString('profile_email') ?? '-';
  String get role => _prefs.getString('profile_role') ?? '-';

  Future<void> register({
    required String name,
    required String email,
    required String role,
  }) async {
    await _prefs.setString('profile_name', name);
    await _prefs.setString('profile_email', email);
    await _prefs.setString('profile_role', role);
    await _prefs.setBool('registration_complete', true);
    notifyListeners();
  }

  /// Поле адреса из прошлого заказа: name, phone, city, street, apt.
  String deliveryField(String field) =>
      _prefs.getString('addr_$field') ??
      (field == 'name' ? _prefs.getString('profile_name') ?? '' : '');

  Future<void> saveDelivery(Map<String, String> fields) async {
    for (final entry in fields.entries) {
      await _prefs.setString('addr_${entry.key}', entry.value);
    }
  }
}
