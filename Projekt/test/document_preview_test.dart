import 'package:flutter_test/flutter_test.dart';

import 'package:bildungsprogramm_app/models/models.dart';

void main() {
  group('DocumentPreview', () {
    test('parst Seitenbilder mit absoluten URLs', () {
      final preview = DocumentPreview.fromJson({
        'documentId': 'd1',
        'title': 'Elternbrief',
        'kind': 'pages',
        'pages': [
          {'path': 'events/e1/previews/d1/page-1.png', 'url': '/api/media/events/e1/previews/d1/page-1.png'},
          {'path': 'events/e1/previews/d1/page-2.png', 'url': '/api/media/events/e1/previews/d1/page-2.png'},
        ],
        'text': null,
        'maxPages': 30,
      }, baseUrl: 'http://localhost:8000');

      expect(preview.kind, 'pages');
      expect(preview.isPaged, isTrue);
      expect(preview.isText, isFalse);
      expect(preview.pages, hasLength(2));
      expect(preview.pages.first.url,
          'http://localhost:8000/api/media/events/e1/previews/d1/page-1.png');
      expect(preview.title, 'Elternbrief');
    });

    test('parst Text- und Fehler-Vorschau', () {
      final text = DocumentPreview.fromJson({
        'documentId': 'd2',
        'kind': 'text',
        'pages': [],
        'text': 'Hallo Welt',
      });
      expect(text.isText, isTrue);
      expect(text.isPaged, isFalse);
      expect(text.text, 'Hallo Welt');

      final unsupported = DocumentPreview.fromJson({
        'documentId': 'd3',
        'kind': 'unsupported',
        'pages': [],
        'text': 'Keine Vorschau',
        'maxPages': 30,
      });
      expect(unsupported.isPaged, isFalse);
      expect(unsupported.isText, isFalse);
      expect(unsupported.maxPages, 30);
    });
  });

  test('EventDocument liefert formatierte Größe', () {
    final doc = EventDocument.fromJson({
      'id': 'd1',
      'title': 'Brief',
      'fileName': 'brief.pdf',
      'filePath': 'events/e1/brief.pdf',
      'mimeType': 'application/pdf',
      'fileSizeBytes': 2 * 1024 * 1024,
    });
    expect(doc.formattedSize, '2.0 MB');
    expect(doc.fileName, 'brief.pdf');
  });
}
