import 'package:shared_preferences/shared_preferences.dart';

/// Einfacher Key-Value-Storage über SharedPreferences.
class Storage {
  static const String _keyAuthToken = 'auth_token';
  static const String _keyUserId = 'user_id';
  static const String _keyUserEmail = 'user_email';
  static const String _keyUserFirstName = 'user_first_name';
  static const String _keyUserLastName = 'user_last_name';
  static const String _keyUserPhone = 'user_phone';
  static const String _keyUserRole = 'user_role';

  static Future<SharedPreferences> _prefs() async => SharedPreferences.getInstance();

  static Future<void> saveToken(String token) async {
    final prefs = await _prefs();
    await prefs.setString(_keyAuthToken, token);
  }

  static Future<String?> getToken() async {
    final prefs = await _prefs();
    return prefs.getString(_keyAuthToken);
  }

  static Future<void> saveUser(String id, String email, {String? firstName, String? lastName, String? phone, String role = 'teilnehmer'}) async {
    final prefs = await _prefs();
    await prefs.setString(_keyUserId, id);
    await prefs.setString(_keyUserEmail, email);
    await prefs.setString(_keyUserFirstName, firstName ?? '');
    await prefs.setString(_keyUserLastName, lastName ?? '');
    await prefs.setString(_keyUserPhone, phone ?? '');
    await prefs.setString(_keyUserRole, role);
  }

  static Future<void> deleteUser() async {
    final prefs = await _prefs();
    await prefs.remove(_keyAuthToken);
    await prefs.remove(_keyUserId);
    await prefs.remove(_keyUserEmail);
    await prefs.remove(_keyUserFirstName);
    await prefs.remove(_keyUserLastName);
    await prefs.remove(_keyUserPhone);
    await prefs.remove(_keyUserRole);
  }

  static Future<bool> hasSession() async {
    final prefs = await _prefs();
    return prefs.getString(_keyAuthToken) != null;
  }
}
