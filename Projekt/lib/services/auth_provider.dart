import 'package:flutter/foundation.dart';

import '../models/auth_user.dart';
import '../models/erklaervideo.dart';
import 'auth_service.dart';
import 'storage.dart';

/// Verwaltet den Authentifizierungszustand der App.
///
/// Beim Start wird geprüft, ob ein persistierter Token existiert. Wenn ja,
/// wird der Benutzer über die API automatisch angemeldet. Bei der Anmeldung
/// und Registrierung werden zusätzlich Geolocations erfasst.
class AuthProvider extends ChangeNotifier {
  AuthProvider(this._service);

  final AuthService _service;

  AuthUser? _user;
  bool _loading = true;

  AuthUser? get user => _user;
  bool get isAuthenticated => _user != null;
  bool get loading => _loading;

  /// Startet die Auth-Logik (token-basiert).
  Future<void> init() async {
    _loading = true;
    notifyListeners();

    try {
      if (await Storage.hasSession()) {
        try {
          _user = await _service.me();
        } catch (_) {
          // Token ungültig/abgelaufen – Session verwerfen.
          await Storage.deleteUser();
          _user = null;
        }
      }
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Meldet den Benutzer an.
  Future<AuthUser> login({
    required String email,
    required String password,
    double? latitude,
    double? longitude,
    double? accuracy,
  }) async {
    final user = await _service.login(
      email: email,
      password: password,
      latitude: latitude,
      longitude: longitude,
      accuracy: accuracy,
    );
    _user = user;
    notifyListeners();
    return user;
  }

  /// Registriert einen neuen Benutzer.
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
    final user = await _service.register(
      email: email,
      password: password,
      firstName: firstName,
      lastName: lastName,
      phone: phone,
      role: role,
      latitude: latitude,
      longitude: longitude,
      accuracy: accuracy,
    );
    _user = user;
    notifyListeners();
    return user;
  }

  /// Aktualisiert das Profil des angemeldeten Benutzers.
  Future<AuthUser> updateProfile({
    String? firstName,
    String? lastName,
    String? phone,
    String? email,
    List<String>? verstandeneSprachen,
  }) async {
    final user = await _service.updateProfile(
      firstName: firstName,
      lastName: lastName,
      phone: phone,
      email: email,
      verstandeneSprachen: verstandeneSprachen,
    );
    _user = user;
    notifyListeners();
    return user;
  }

  /// Lädt ein neues Profilbild für den angemeldeten Benutzer hoch.
  Future<AuthUser> uploadAvatar(PickedFile file) async {
    final user = await _service.uploadAvatar(file);
    _user = user;
    notifyListeners();
    return user;
  }

  /// Entfernt das Profilbild des angemeldeten Benutzers.
  Future<AuthUser> deleteAvatar() async {
    final user = await _service.deleteAvatar();
    _user = user;
    notifyListeners();
    return user;
  }

  /// Meldet den Benutzer ab und löscht die Session.
  Future<void> logout() async {
    await _service.logout();
    _user = null;
    notifyListeners();
  }
}
