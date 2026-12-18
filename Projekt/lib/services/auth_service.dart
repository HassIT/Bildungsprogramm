import 'package:dio/dio.dart';
import 'package:geolocator/geolocator.dart';
import '../models/auth_user.dart';
import '../models/erklaervideo.dart';
import 'api_client.dart';
import 'storage.dart';
import '../l10n/l10n.dart';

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

  /// Position für Anmeldung/Registrierung: Die gerätespezifische
  /// Standardadresse kann die automatische Geolokalisierung übersteuern oder
  /// als Fallback dienen, wenn keine aktuelle Position ermittelt wird.
  static Future<(double? latitude, double? longitude, double? accuracy)?> getPreferredLocation() async {
    final fallback = await Storage.getDefaultAddress();
    if (fallback != null && await Storage.useDefaultAddress()) {
      return (fallback.latitude, fallback.longitude, null);
    }

    final current = await getCurrentLocation();
    if (current != null) return current;

    if (fallback != null) {
      return (fallback.latitude, fallback.longitude, null);
    }
    return null;
  }

  /// Öffentliche URL für ein Profilbild (relativer Medienpfad).
  String? mediaUrl(String? path) {
    if (path == null || path.trim().isEmpty) return null;
    return '${_client.baseUrl}/api/media/$path';
  }

  static List<String> _languagesFromJson(dynamic value) {
    final result = <String>[];
    if (value is List) {
      for (final entry in value) {
        final code = entry.toString().trim().toLowerCase();
        if (code.isNotEmpty && !result.contains(code)) result.add(code);
      }
    } else if (value is String) {
      for (final part in value.split(',')) {
        final code = part.trim().toLowerCase();
        if (code.isNotEmpty && !result.contains(code)) result.add(code);
      }
    }
    return result.isEmpty ? const ['de'] : result;
  }

  AuthUser _userFromJson(Map<String, dynamic> data, {String? authToken}) {
    return AuthUser(
      id: (data['id'] as num).toString(),
      email: data['email'] as String,
      firstName: data['firstName'] as String?,
      lastName: data['lastName'] as String?,
      phone: data['phone'] as String?,
      avatarPath: data['avatarPath'] as String?,
      verstandeneSprachen: _languagesFromJson(data['verstandeneSprachen']),
      role: data['role'] as String,
      barcodeCode: data['barcodeCode'] as String?,
      deputiesEnabled: data['deputiesEnabled'] != false,
      authToken: authToken ?? data['authToken'] as String?,
    );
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

    final user = _userFromJson(json);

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

    final user = _userFromJson(data);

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
    List<String>? verstandeneSprachen,
  }) async {
    final body = <String, dynamic>{};
    if (firstName != null) body['firstName'] = firstName;
    if (lastName != null) body['lastName'] = lastName;
    if (phone != null) body['phone'] = phone;
    if (email != null) body['email'] = email;
    if (verstandeneSprachen != null) {
      body['verstandeneSprachen'] = verstandeneSprachen;
    }

    if (body.isEmpty) {
      final meUser = await me();
      return meUser;
    }

    final token = await Storage.getToken();
    final data = await _client.patch('/api/auth/profile', body: body);

    final updated = _userFromJson(data, authToken: token);

    await Storage.saveUser(updated.id, updated.email,
        firstName: updated.firstName, lastName: updated.lastName, phone: updated.phone, role: updated.role);

    return updated;
  }

  /// Aktuelle Benutzerdaten holen.
  Future<AuthUser> me() async {
    final token = await Storage.getToken();
    if (token == null) throw AuthException(l10n.auth_notLoggedIn);

    final data = await _client.getObject('/api/auth/me');

    return _userFromJson(data, authToken: token);
  }

  /// Profilbild des angemeldeten Benutzers hochladen.
  Future<AuthUser> uploadAvatar(PickedFile file) async {
    await _client.postMultipart(
      '/api/auth/avatar',
      files: {
        'avatar': [
          MultipartFile.fromBytes(
            file.bytes,
            filename: file.name,
            contentType: DioMediaType.parse(file.mimeType),
          ),
        ],
      },
    );
    return me();
  }

  /// Profilbild des angemeldeten Benutzers entfernen.
  Future<AuthUser> deleteAvatar() async {
    await _client.delete('/api/auth/avatar');
    return me();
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
