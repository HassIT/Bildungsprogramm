import 'package:flutter/foundation.dart';

/// Zentrale API-Konfiguration.
///
/// Die Basis-URL kann beim Start überschrieben werden:
/// `flutter run --dart-define=API_BASE_URL=http://192.168.1.20:8000`
class ApiConfig {
  const ApiConfig._();

  static const String _definedBaseUrl = String.fromEnvironment('API_BASE_URL');

  static String get baseUrl {
    if (_definedBaseUrl.isNotEmpty) return _definedBaseUrl;

    if (kIsWeb) return 'http://localhost:8000';

    // Android-Emulator erreicht den Host über 10.0.2.2.
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000';
    }

    return 'http://localhost:8000';
  }
}
