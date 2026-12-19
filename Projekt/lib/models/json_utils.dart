/// Kleine Helfer für robustes JSON-Parsing.
library;

String readString(dynamic value, [String fallback = '']) {
  if (value == null) return fallback;
  return value.toString();
}

String? readStringOrNull(dynamic value) {
  if (value == null) return null;
  final text = value.toString().trim();
  return text.isEmpty ? null : text;
}

int readInt(dynamic value, [int fallback = 0]) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? fallback;
}

int? readIntOrNull(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString());
}

double? readDoubleOrNull(dynamic value) {
  if (value == null) return null;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString());
}

bool readBool(dynamic value, [bool fallback = false]) {
  if (value is bool) return value;
  if (value is num) return value != 0;
  if (value is String) {
    return value.toLowerCase() == 'true' || value == '1';
  }
  return fallback;
}

DateTime? readDate(dynamic value) {
  if (value == null) return null;
  return DateTime.tryParse(value.toString());
}

Map<String, dynamic> asMap(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return value.map((key, v) => MapEntry(key.toString(), v));
  return const {};
}

/// Liest eine Sprachliste aus einem JSON-Array oder einer kommagetrennten Liste.
List<String> readStringList(dynamic value) {
  final raw = value is List
      ? value
      : (value is String ? value.split(',') : const []);
  final result = <String>[];
  for (final entry in raw) {
    final code = entry.toString().trim().toLowerCase();
    if (code.isNotEmpty && !result.contains(code)) result.add(code);
  }
  return result;
}

List<Map<String, dynamic>> asMapList(dynamic value) {
  if (value is! List) return const [];
  return value.map(asMap).toList(growable: false);
}
