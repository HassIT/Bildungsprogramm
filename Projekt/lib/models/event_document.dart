import 'json_utils.dart';

/// Ein an einen Termin angehängtes Dokument inkl. Inhaltsbeschreibung.
class EventDocument {
  const EventDocument({
    required this.id,
    required this.title,
    this.description,
    this.filePath,
    this.fileName,
    this.mimeType,
    this.fileSizeBytes,
  });

  final String id;
  final String title;
  final String? description;
  final String? filePath;
  final String? fileName;
  final String? mimeType;
  final int? fileSizeBytes;

  String get formattedSize {
    final size = fileSizeBytes;
    if (size == null || size <= 0) return '';
    if (size >= 1024 * 1024) {
      return '${(size / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    if (size >= 1024) return '${(size / 1024).toStringAsFixed(0)} KB';
    return '$size B';
  }

  factory EventDocument.fromJson(Map<String, dynamic> json) {
    return EventDocument(
      id: readString(json['id']),
      title: readString(json['title']),
      description: readStringOrNull(json['description']),
      filePath: readStringOrNull(json['filePath']),
      fileName: readStringOrNull(json['fileName']),
      mimeType: readStringOrNull(json['mimeType']),
      fileSizeBytes: readIntOrNull(json['fileSizeBytes']),
    );
  }
}
