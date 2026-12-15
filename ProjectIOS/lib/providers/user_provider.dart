import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// User profile, login state and saved delivery details.
class UserProvider extends ChangeNotifier {
  static const _passwordKey = 'password';

  final SharedPreferences _prefs;

  /// The password is kept in the iOS Keychain / Android Keystore,
  /// not in SharedPreferences (which is plain text).
  final FlutterSecureStorage _secure = const FlutterSecureStorage();

  UserProvider(this._prefs);

  bool get isRegistered => _prefs.getBool('registration_complete') ?? false;

  // Users who registered before login existed stay logged in.
  bool get isLoggedIn => _prefs.getBool('logged_in') ?? isRegistered;

  String get name => _prefs.getString('profile_name') ?? 'Guest';
  String get email => _prefs.getString('profile_email') ?? '-';
  String get role => _prefs.getString('profile_role') ?? '-';

  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    await _secure.write(key: _passwordKey, value: password);
    await _prefs.setString('profile_name', name);
    await _prefs.setString('profile_email', email);
    await _prefs.setString('profile_role', role);
    await _prefs.setBool('registration_complete', true);
    await _prefs.setBool('logged_in', true);
    notifyListeners();
  }

  /// Returns true if the email and password match the saved account.
  Future<bool> login(String email, String password) async {
    final savedPassword = await _secure.read(key: _passwordKey);
    if (!isRegistered || savedPassword == null) return false;

    final sameEmail = email.trim().toLowerCase() == this.email.toLowerCase();
    if (!sameEmail || password != savedPassword) return false;

    await _prefs.setBool('logged_in', true);
    notifyListeners();
    return true;
  }

  /// Profile and password stay saved, so the user can log in again.
  Future<void> logout() async {
    await _prefs.setBool('logged_in', false);
    notifyListeners();
  }

  /// Saved delivery field: name, phone, city, street or apt.
  String deliveryField(String field) {
    final saved = _prefs.getString('addr_$field');
    if (saved != null) return saved;
    // First order: use the name from registration.
    if (field == 'name') return _prefs.getString('profile_name') ?? '';
    return '';
  }

  Future<void> saveDelivery(Map<String, String> fields) async {
    for (final entry in fields.entries) {
      await _prefs.setString('addr_${entry.key}', entry.value);
    }
  }
}
