import 'package:geolocator/geolocator.dart';
import '../models/auth_user.dart';
import 'api_client.dart';
import 'storage.dart';

/// Service für Auth-Operationen: Login, Register, Logout, Profile, Geolocation.
class AuthService {
  AuthService(this._client);

  final ApiClient _client;

  /// Prüft Geolocation-Berechtigungen.
  static Future<bool> get locationServiceEnabled async => Geolocator.isLocationServiceEnabled();

  static Future<bool> get locationPermission async {
    final status = await Geolocator.requestPermission();
    return status == LocationPermission.whileInUse || status == LocationPermission.always;
  }

  /// Holt die aktuelle Position.
  static Future<Position?> getCurrentPosition() async {
    final hasPermission = await locationPermission;
    if (!hasPermission) return null;

    try {
      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );
    } catch (_) {
      return null;
    }
  }

  /// Holt die aktuelle Position mit Koordinaten.
  static Future<(double? latitude, double? longitude, double? accuracy)?> getCurrentLocation() async {
    final position = await getCurrentPosition();
    if (position == null) return null;
    return (position.latitude, position.longitude, position.accuracy);
  }

  /// Benutzer registrieren.
  Future<AuthUser> register({
    required String email,
    required String password,
    String? firstName,
    String? lastName,
    String? phone,
    String role = 'teilnehmer',
    double? latitude,
    double? longitude,
    double? accuracy,
  }) async {
    final data = <String, dynamic>{
      'email': email,
      'password': password,
      'role': role,
      if (firstName != null) 'firstName': firstName,
      if (lastName != null) 'lastName': lastName,
      if (phone != null) 'phone': phone,
    };

    final json = await _client.post('/api/auth/register', body: data);

    final user = AuthUser(
      id: (json['id'] as num).toString(),
      email: json['email'] as String,
      firstName: json['firstName'] as String?,
      lastName: json['lastName'] as String?,
      phone: json['phone'] as String?,
      role: json['role'] as String,
      barcodeCode: json['barcodeCode'] as String?,
      deputiesEnabled: json['deputiesEnabled'] != false,
      authToken: json['authToken'] as String,
    );

    await Storage.saveToken(json['authToken'] as String);
    await Storage.saveUser(user.id, user.email,
        firstName: user.firstName, lastName: user.lastName, phone: user.phone, role: user.role);

    // Geolocation direkt speichern
    if (latitude != null && longitude != null) {
      await logGeolocation(latitude, longitude, accuracy);
    }

    return user;
  }

  /// Benutzer anmelden.
  Future<AuthUser> login({
    required String email,
    required String password,
    double? latitude,
    double? longitude,
    double? accuracy,
  }) async {
    final data = await _client.post('/api/auth/login', body: {
      'email': email,
      'password': password,
    });

    final user = AuthUser(
      id: (data['id'] as num).toString(),
      email: data['email'] as String,
      firstName: data['firstName'] as String?,
      lastName: data['lastName'] as String?,
      phone: data['phone'] as String?,
      role: data['role'] as String,
      barcodeCode: data['barcodeCode'] as String?,
      deputiesEnabled: data['deputiesEnabled'] != false,
      authToken: data['authToken'] as String,
    );

    await Storage.saveToken(data['authToken'] as String);
    await Storage.saveUser(user.id, user.email,
        firstName: user.firstName, lastName: user.lastName, phone: user.phone, role: user.role);

    // Geolocation speichern
    if (latitude != null && longitude != null) {
      await logGeolocation(latitude, longitude, accuracy);
    }

    return user;
  }

  /// Profil des aktuellen Benutzers bearbeiten.
  Future<AuthUser> updateProfile({
    String? firstName,
    String? lastName,
    String? phone,
    String? email,
  }) async {
    final body = <String, dynamic>{};
    if (firstName != null) body['firstName'] = firstName;
    if (lastName != null) body['lastName'] = lastName;
    if (phone != null) body['phone'] = phone;
    if (email != null) body['email'] = email;

    if (body.isEmpty) {
      final meUser = await me();
      return meUser;
    }

    final token = await Storage.getToken();
    final data = await _client.patch('/api/auth/profile', body: body);

    final updated = AuthUser(
      id: (data['id'] as num).toString(),
      email: data['email'] as String,
      firstName: data['firstName'] as String?,
      lastName: data['lastName'] as String?,
      phone: data['phone'] as String?,
      role: data['role'] as String,
      barcodeCode: data['barcodeCode'] as String?,
      deputiesEnabled: data['deputiesEnabled'] != false,
      authToken: token,
    );

    await Storage.saveUser(updated.id, updated.email,
        firstName: updated.firstName, lastName: updated.lastName, phone: updated.phone, role: updated.role);

    return updated;
  }

  /// Aktuelle Benutzerdaten holen.
  Future<AuthUser> me() async {
    final token = await Storage.getToken();
    if (token == null) throw const AuthException('Nicht angemeldet.');

    final data = await _client.getObject('/api/auth/me');

    final user = AuthUser(
      id: (data['id'] as num).toString(),
      email: data['email'] as String,
      firstName: data['firstName'] as String?,
      lastName: data['lastName'] as String?,
      phone: data['phone'] as String?,
      role: data['role'] as String,
      barcodeCode: data['barcodeCode'] as String?,
      deputiesEnabled: data['deputiesEnabled'] != false,
      authToken: token,
    );

    return user;
  }

  /// Geolocation speichern.
  Future<void> logGeolocation(double latitude, double longitude, [double? accuracy]) async {
    final token = await Storage.getToken();
    if (token == null) return;

    await _client.post('/api/auth/geolocation', body: {
      'latitude': latitude,
      'longitude': longitude,
      if (accuracy != null) 'accuracy': accuracy,
    });
  }

  /// Abmelden.
  Future<void> logout() async {
    final token = await Storage.getToken();
    if (token != null) {
      try {
        await _client.post('/api/auth/logout', body: {});
      } catch (_) {}
    }
    await Storage.deleteUser();
  }

  /// Prüft ob der Benutzer aktuell eingeloggt ist (über Token).
  Future<bool> isLoggedIn() async {
    final token = await Storage.getToken();
    return token != null;
  }
}

class AuthException implements Exception {
  const AuthException(this.message);
  final String message;
  @override
  String toString() => message;
}
