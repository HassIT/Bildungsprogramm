import 'package:flutter_test/flutter_test.dart';
import 'package:bildungsprogramm_app/models/knowledge_node.dart';
import 'package:bildungsprogramm_app/models/youtube_video.dart';
import 'package:bildungsprogramm_app/models/community_note.dart';

void main() {
  group('KnowledgeNode', () {
    test('fromJson mit allen Feldern', () {
      final json = {
        'id': 1,
        'titel': 'Einführung',
        'parentId': null,
        'detailgrad': 0,
        'status': 'geprueft',
        'beschreibung': 'Grundlagen',
        'schwierigkeit': 'einfach',
        'lernzeitMin': 30,
        'voraussetzungId': null,
        'childCount': 2,
        'videoCount': 1,
        'noteCount': 0,
        'children': [],
        'videos': [],
        'notes': [],
        'ancestors': [],
      };
      final node = KnowledgeNode.fromJson(json);
      expect(node.id, 1);
      expect(node.titel, 'Einführung');
      expect(node.detailgrad, 0);
      expect(node.status, 'geprueft');
      expect(node.beschreibung, 'Grundlagen');
      expect(node.schwierigkeit, 'einfach');
      expect(node.lernzeitMin, 30);
      expect(node.isVerified, isTrue);
      expect(node.hasChildren, isTrue);
    });

    test('fromJson mit Children', () {
      final json = {
        'id': 1,
        'titel': 'Oberthema',
        'detailgrad': 0,
        'childCount': 1,
        'children': [
          {
            'id': 2,
            'titel': 'Unterkapitel',
            'detailgrad': 1,
          },
        ],
      };
      final node = KnowledgeNode.fromJson(json);
      expect(node.id, 1);
      expect(node.hasChildren, isTrue);
      expect(node.children, hasLength(1));
      expect(node.children.first.titel, 'Unterkapitel');
    });

    test('fromJson mit Videos', () {
      final json = {
        'id': 1,
        'titel': 'Thema',
        'videos': [
          {
            'id': 10,
            'videoId': 'dQw4w9WgXcQ',
            'titel': 'Erklärvideo',
          },
        ],
      };
      final node = KnowledgeNode.fromJson(json);
      expect(node.videos, hasLength(1));
      expect(node.videos.first.videoId, 'dQw4w9WgXcQ');
    });

    test('fromJson mit Notes', () {
      final json = {
        'id': 1,
        'titel': 'Thema',
        'notes': [
          {
            'noteId': 'n1',
            'treeId': 1,
            'autor': 'Max',
            'notizText': 'Notizinhalt',
          },
        ],
      };
      final node = KnowledgeNode.fromJson(json);
      expect(node.notes, hasLength(1));
      expect(node.notes.first.notizText, 'Notizinhalt');
      expect(node.notes.first.autor, 'Max');
    });

    test('fromJson mit Ancestors', () {
      final json = {
        'id': 3,
        'titel': 'Blatt',
        'ancestors': [
          {'id': 1, 'titel': 'Wurzel', 'detailgrad': 0},
          {'id': 2, 'titel': 'Zweig', 'detailgrad': 1},
        ],
      };
      final node = KnowledgeNode.fromJson(json);
      expect(node.ancestors, hasLength(2));
      expect(node.ancestors.first.titel, 'Wurzel');
      expect(node.ancestors[1].titel, 'Zweig');
    });

    test('Status-Flags', () {
      final verified = const KnowledgeNode(id: 1, titel: 'X', status: 'geprueft');
      expect(verified.isVerified, isTrue);
      expect(verified.hasChildren, isFalse);

      final unverified = const KnowledgeNode(id: 1, titel: 'X', status: 'angelegt');
      expect(unverified.isVerified, isFalse);
      expect(unverified.status, 'angelegt');

      final withChildren = const KnowledgeNode(id: 1, titel: 'X', childCount: 5);
      expect(withChildren.hasChildren, isTrue);
    });

    test('Default-Werte', () {
      final node = const KnowledgeNode(id: 1, titel: 'Test');
      expect(node.status, 'angelegt');
      expect(node.detailgrad, 0);
      expect(node.childCount, 0);
      expect(node.videoCount, 0);
      expect(node.noteCount, 0);
      expect(node.sprache, 'de');
      expect(node.sprachen, ['de']);
      expect(node.beschreibung, isNull);
      expect(node.schwierigkeit, isNull);
      expect(node.lernzeitMin, isNull);
      expect(node.isVerified, isFalse);
    });

    test('parst mehrere Sprachen aus Array oder Kommaliste', () {
      final arrayNode = KnowledgeNode.fromJson({
        'id': 1,
        'titel': 'Mehrsprachig',
        'sprache': 'de',
        'sprachen': ['de', 'en', 'fr'],
      });
      expect(arrayNode.sprachen, ['de', 'en', 'fr']);

      final stringNode = KnowledgeNode.fromJson({
        'id': 2,
        'titel': 'Mehrsprachig',
        'sprache': 'pl',
        'sprachen': 'pl, de',
      });
      expect(stringNode.sprache, 'pl');
      expect(stringNode.sprachen, ['pl', 'de']);
    });

    test('fällt ohne sprachen-Feld auf die Einzelsprache zurück', () {
      final node = KnowledgeNode.fromJson({
        'id': 3,
        'titel': 'Einsprachig',
        'sprache': 'es',
      });
      expect(node.sprachen, ['es']);
    });
  });

  group('TreePathItem', () {
    test('fromJson', () {
      final json = {'id': 1, 'titel': 'Wurzel', 'detailgrad': 0};
      final item = TreePathItem.fromJson(json);
      expect(item.id, 1);
      expect(item.titel, 'Wurzel');
      expect(item.detailgrad, 0);
    });

    test('Konstruktor', () {
      const item = TreePathItem(id: 1, titel: 'Test', detailgrad: 2);
      expect(item.id, 1);
      expect(item.detailgrad, 2);
      expect(item.sprachen, ['de']);
    });

    test('parst Sprachen aus JSON mit Fallback', () {
      final withList = TreePathItem.fromJson({
        'id': 1,
        'titel': 'Wurzel',
        'sprachen': 'de,en',
      });
      expect(withList.sprachen, ['de', 'en']);

      final withoutList = TreePathItem.fromJson({
        'id': 2,
        'titel': 'Wurzel',
      });
      expect(withoutList.sprachen, ['de']);
    });
  });

  group('YoutubeVideo', () {
    test('fromJson mit allen Feldern', () {
      final json = {
        'id': 1,
        'treeId': 10,
        'videoId': 'dQw4w9WgXcQ',
        'titel': 'Erklärvideo',
        'beschreibung': 'Eine Beschreibung',
        'transkript': 'Transkript',
        'kanal': 'KanalName',
        'dauer': '00:10:00',
        'thumbnailUrl': 'https://img.youtube.com/vi/xyz.jpg',
        'url': 'https://youtube.com/watch?v=xyz',
        'sprache': 'de',
        'schwierigkeit': 'mittel',
        'treeTitel': 'Baum-Titel',
      };
      final video = YoutubeVideo.fromJson(json);
      expect(video.id, 1);
      expect(video.treeId, 10);
      expect(video.videoId, 'dQw4w9WgXcQ');
      expect(video.titel, 'Erklärvideo');
      expect(video.beschreibung, 'Eine Beschreibung');
      expect(video.transkript, 'Transkript');
      expect(video.dauer, '00:10:00');
      expect(video.thumbnailUrl, 'https://img.youtube.com/vi/xyz.jpg');
      expect(video.sprache, 'de');
      expect(video.schwierigkeit, 'mittel');
      expect(video.treeTitel, 'Baum-Titel');
    });

    test('Default-Werte', () {
      final json = {
        'id': 1,
        'treeId': 10,
        'videoId': 'abc123',
        'titel': 'Test',
      };
      final video = YoutubeVideo.fromJson(json);
      expect(video.kanal, '');
      expect(video.url, '');
      expect(video.sprache, 'de');
      expect(video.beschreibung, isNull);
      expect(video.transkript, isNull);
      expect(video.dauer, isNull);
    });

    test('url ist leer wenn nicht angegeben', () {
      final video = YoutubeVideo(
        id: 1,
        treeId: 10,
        videoId: 'abc123',
        titel: 'Test',
      );
      expect(video.url, '');
      expect(video.sprachen, ['de']);
    });

    test('parst Übersetzungssprachen aus Array und Kommaliste', () {
      final arrayVideo = YoutubeVideo.fromJson({
        'id': 1,
        'treeId': 10,
        'videoId': 'abc',
        'titel': 'Test',
        'sprache': 'en',
        'sprachen': ['en', 'de', 'pl'],
      });
      expect(arrayVideo.sprachen, ['en', 'de', 'pl']);

      final stringVideo = YoutubeVideo.fromJson({
        'id': 2,
        'treeId': 10,
        'videoId': 'def',
        'titel': 'Test',
        'sprache': 'fr',
        'sprachen': 'fr,es',
      });
      expect(stringVideo.sprachen, ['fr', 'es']);
    });

    test('fällt ohne sprachen-Feld auf die Einzelsprache zurück', () {
      final video = YoutubeVideo.fromJson({
        'id': 3,
        'treeId': 10,
        'videoId': 'ghi',
        'titel': 'Test',
        'sprache': 'es',
      });
      expect(video.sprachen, ['es']);
    });
  });

  group('CommunityNote', () {
    test('fromJson mit allen Feldern', () {
      final json = {
        'noteId': 'n1',
        'treeId': 1,
        'autor': 'Max',
        'notizText': 'Meine Notiz',
        'erstelltAm': '2026-12-09T10:00:00',
        'kategorie': 'praxistipp',
        'verifiziert': true,
      };
      final note = CommunityNote.fromJson(json);
      expect(note.noteId, 'n1');
      expect(note.treeId, 1);
      expect(note.autor, 'Max');
      expect(note.notizText, 'Meine Notiz');
      expect(note.erstelltAm, isNotNull);
      expect(note.kategorie, 'praxistipp');
      expect(note.verifiziert, isTrue);
    });

    test('Default-Werte', () {
      final json = {'noteId': 'n1', 'treeId': 1, 'autor': 'Max', 'notizText': 'X'};
      final note = CommunityNote.fromJson(json);
      expect(note.erstelltAm, isNull);
      expect(note.kategorie, 'praxistipp');
      expect(note.verifiziert, isFalse);
    });
  });
}
