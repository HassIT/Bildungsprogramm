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
  static const String _keyDefaultAddress = 'device_default_address';
  static const String _keyDefaultAddressLat = 'device_default_address_lat';
  static const String _keyDefaultAddressLng = 'device_default_address_lng';
  static const String _keyUseDefaultAddress = 'device_use_default_address';

  static Future<SharedPreferences> _prefs() async => SharedPreferences.getInstance();

  /// Gerätespezifische Standardadresse (bleibt beim Abmelden erhalten).
  static Future<void> saveDefaultAddress({
    required String address,
    required double latitude,
    required double longitude,
  }) async {
    final prefs = await _prefs();
    await prefs.setString(_keyDefaultAddress, address);
    await prefs.setDouble(_keyDefaultAddressLat, latitude);
    await prefs.setDouble(_keyDefaultAddressLng, longitude);
  }

  static Future<DefaultAddress?> getDefaultAddress() async {
    final prefs = await _prefs();
    final address = prefs.getString(_keyDefaultAddress);
    final latitude = prefs.getDouble(_keyDefaultAddressLat);
    final longitude = prefs.getDouble(_keyDefaultAddressLng);
    if (address == null || address.trim().isEmpty || latitude == null || longitude == null) {
      return null;
    }
    return DefaultAddress(address: address, latitude: latitude, longitude: longitude);
  }

  static Future<void> clearDefaultAddress() async {
    final prefs = await _prefs();
    await prefs.remove(_keyDefaultAddress);
    await prefs.remove(_keyDefaultAddressLat);
    await prefs.remove(_keyDefaultAddressLng);
    await prefs.remove(_keyUseDefaultAddress);
  }

  /// true = Standardadresse übersteuert die automatische Geolokalisierung,
  /// false = dient nur als Fallback, wenn keine Position ermittelt wird.
  static Future<bool> useDefaultAddress() async {
    final prefs = await _prefs();
    return prefs.getBool(_keyUseDefaultAddress) ?? true;
  }

  static Future<void> setUseDefaultAddress(bool value) async {
    final prefs = await _prefs();
    await prefs.setBool(_keyUseDefaultAddress, value);
  }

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

/// Auf diesem Gerät gespeicherte Standardadresse inklusive Koordinaten.
class DefaultAddress {
  const DefaultAddress({
    required this.address,
    required this.latitude,
    required this.longitude,
  });

  final String address;
  final double latitude;
  final double longitude;
}
