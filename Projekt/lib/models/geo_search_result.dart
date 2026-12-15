import 'json_utils.dart';

/// Treffer der Adress-Geokodierung (Anzeigename + Koordinaten).
class GeoSearchResult {
  const GeoSearchResult({
    required this.displayName,
    required this.latitude,
    required this.longitude,
    this.category,
    this.type,
  });

  final String displayName;
  final double latitude;
  final double longitude;
  final String? category;
  final String? type;

  factory GeoSearchResult.fromJson(Map<String, dynamic> json) {
    return GeoSearchResult(
      displayName: readString(json['displayName']),
      latitude: readDoubleOrNull(json['latitude']) ?? 0,
      longitude: readDoubleOrNull(json['longitude']) ?? 0,
      category: readStringOrNull(json['category']),
      type: readStringOrNull(json['type']),
    );
  }
}
