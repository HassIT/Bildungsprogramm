import 'package:flutter_test/flutter_test.dart';
import 'package:bildungsprogramm_app/models/learning_material.dart';

void main() {
  group('LearningMaterial', () {
    test('fromJson mit allen Feldern', () {
      final json = {
        'id': 'm1',
        'title': 'Arbeitsblatt 1',
        'description': 'Übung zu Thema 1',
        'content': 'Inhalt des Dokuments',
        'courseName': 'Kreatives Gestalten',
        'materialType': 'arbeitsblatt',
        'hasContent': true,
        'fileSizeBytes': 204800,
        'downloadCount': 5,
      };
      final material = LearningMaterial.fromJson(json);
      expect(material.id, 'm1');
      expect(material.title, 'Arbeitsblatt 1');
      expect(material.description, 'Übung zu Thema 1');
      expect(material.content, 'Inhalt des Dokuments');
      expect(material.courseName, 'Kreatives Gestalten');
      expect(material.materialType, 'arbeitsblatt');
      expect(material.hasContent, isTrue);
      expect(material.fileSizeBytes, 204800);
      expect(material.downloadCount, 5);
    });

    test('hasContent erkennt nicht-leeren Content', () {
      final json = {
        'id': 'm1',
        'title': 'Test',
        'content': 'Hat Inhalt',
        'hasContent': false,
      };
      final material = LearningMaterial.fromJson(json);
      expect(material.hasContent, isTrue);
    });

    test('hasContent ist true bei leerem Content aber hasContent-Flag', () {
      final json = {
        'id': 'm1',
        'title': 'Test',
        'content': '',
        'hasContent': true,
      };
      final material = LearningMaterial.fromJson(json);
      expect(material.hasContent, isTrue);
    });

    test('Default-Werte', () {
      final material = const LearningMaterial(
        id: 'm1',
        title: 'Test',
      );
      expect(material.description, isNull);
      expect(material.content, isNull);
      expect(material.courseName, isNull);
      expect(material.materialType, 'dokument');
      expect(material.hasContent, isFalse);
      expect(material.fileSizeBytes, isNull);
      expect(material.downloadCount, 0);
    });

    test('fromJson mit nur Pflichtfeldern', () {
      final json = {
        'id': 'm1',
        'title': 'Minimales Material',
      };
      final material = LearningMaterial.fromJson(json);
      expect(material.id, 'm1');
      expect(material.title, 'Minimales Material');
      expect(material.materialType, 'dokument');
    });
  });
}
