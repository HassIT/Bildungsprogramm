import 'package:flutter/foundation.dart';

/// Zentrale API-Konfiguration.
///
/// Reihenfolge:
/// 1. `--dart-define=API_BASE_URL=…` (explizit, hat Vorrang)
/// 2. Web: gleicher Host wie die ausgelieferte App, Port aus `API_PORT`
/// 3. Android-Emulator: `10.0.2.2`
/// 4. Sonst: `localhost`
class ApiConfig {
  const ApiConfig._();

  static const String _definedBaseUrl = String.fromEnvironment('API_BASE_URL');
  static const int _webPort = int.fromEnvironment('API_PORT', defaultValue: 8000);

  static String get baseUrl {
    if (_definedBaseUrl.isNotEmpty) return _definedBaseUrl;

    if (kIsWeb) {
      // So funktioniert die App auch, wenn sie über eine LAN-IP oder einen
      // anderen Hostnamen geöffnet wird (nicht nur über localhost).
      final base = Uri.base;
      final host = base.host.isEmpty ? 'localhost' : base.host;
      final scheme = base.scheme.isEmpty ? 'http' : base.scheme;
      return '$scheme://$host:$_webPort';
    }

    // Android-Emulator erreicht den Host über 10.0.2.2.
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000';
    }

    return 'http://localhost:8000';
  }
}
