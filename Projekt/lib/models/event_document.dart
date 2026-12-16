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

/// Eine Vorschauseite eines Dokuments (Bild-URL).
class DocumentPreviewPage {
  const DocumentPreviewPage({required this.path, required this.url});

  final String path;
  final String url;
}

/// Serverseitig erzeugte Vorschau eines Termin-Dokuments.
class DocumentPreview {
  const DocumentPreview({
    required this.documentId,
    this.title,
    this.description,
    this.fileName,
    this.mimeType,
    this.kind = 'unsupported',
    this.pages = const [],
    this.text,
    this.maxPages = 30,
  });

  final String documentId;
  final String? title;
  final String? description;
  final String? fileName;
  final String? mimeType;

  /// `pages` (Word/Office/PDF/RTF), `image`, `text` oder `unsupported`.
  final String kind;
  final List<DocumentPreviewPage> pages;
  final String? text;
  final int maxPages;

  bool get isText => kind == 'text';
  bool get isImage => kind == 'image';
  bool get isPaged => kind == 'pages' || kind == 'image';

  factory DocumentPreview.fromJson(
    Map<String, dynamic> json, {
    String baseUrl = '',
  }) {
    String absolute(String raw) {
      if (raw.startsWith('http://') || raw.startsWith('https://')) return raw;
      if (baseUrl.isEmpty) return raw;
      return raw.startsWith('/') ? '$baseUrl$raw' : '$baseUrl/$raw';
    }

    final rawPages = asMapList(json['pages']);
    return DocumentPreview(
      documentId: readString(json['documentId']),
      title: readStringOrNull(json['title']),
      description: readStringOrNull(json['description']),
      fileName: readStringOrNull(json['fileName']),
      mimeType: readStringOrNull(json['mimeType']),
      kind: readString(json['kind'], 'unsupported'),
      pages: rawPages
          .map((page) => DocumentPreviewPage(
                path: readString(page['path']),
                url: absolute(readString(page['url'])),
              ))
          .toList(growable: false),
      text: readStringOrNull(json['text']),
      maxPages: readIntOrNull(json['maxPages']) ?? 30,
    );
  }
}
