import 'api_config.dart';

/// Konfiguration für die Kartenkacheln.
///
/// Die Kacheln werden über das eigene Backend geladen
/// (`<API_BASE_URL>/tiles/{z}/{x}/{y}.png`). Der nginx-Gateway holt sie von
/// OpenStreetMap, setzt einen aussagekräftigen User-Agent und cached sie.
///
/// Direkte OSM-Aufrufe aus dem Browser bzw. der webOS-Web-App scheitern, weil
/// dort kein eigener User-Agent/Referer gesetzt werden kann. OpenStreetMap
/// antwortet dann mit
/// `HTTP 403 "Access blocked – App is not following the tile usage policy"`.
/// Über den Proxy werden die Anfragen policy-konform und deutlich seltener
/// (Cache) gestellt.
class MapConfig {
  const MapConfig._();

  static String get tileUrlTemplate =>
      '${ApiConfig.baseUrl}/tiles/{z}/{x}/{y}.png';

  /// OSM liefert Rasterkacheln bis Zoom 19.
  static const int maxNativeZoom = 19;

  /// Pflicht-Attribution für OpenStreetMap.
  static const String attribution = '© OpenStreetMap-Mitwirkende';

  /// Wird auf Nicht-Web-Plattformen als User-Agent gesendet.
  static const String userAgentPackageName = 'de.bildungsprogramm.app';
}
