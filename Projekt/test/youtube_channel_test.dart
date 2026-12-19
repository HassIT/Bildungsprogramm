import 'package:flutter_test/flutter_test.dart';
import 'package:bildungsprogramm_app/models/youtube_channel.dart';

void main() {
  group('YouTubeChannel', () {
    test('fromJson mit allen Feldern', () {
      final channel = YouTubeChannel.fromJson({
        'id': 30,
        'kanalId': 'UC123',
        'kanalName': 'Kurzgesagt',
        'kanalUrl': 'https://www.youtube.com/@kurzgesagt',
        'kanalBanner': 'https://example.org/banner.jpg',
        'kanalBeschreibung': 'Beschreibung',
        'sprache': 'en',
        'createdBy': 7,
        'canEdit': true,
        'canDelete': true,
        'status': 'importing',
        'fortschritt': 42,
        'nachricht': 'Videos werden geladen',
        'fehler': null,
        'videoCount': 12,
        'createdAt': '2026-12-19 01:10:11',
        'finishedAt': null,
      });
      expect(channel.id, 30);
      expect(channel.kanalId, 'UC123');
      expect(channel.kanalName, 'Kurzgesagt');
      expect(channel.sprache, 'en');
      expect(channel.createdBy, 7);
      expect(channel.canEdit, isTrue);
      expect(channel.canDelete, isTrue);
      expect(channel.status, 'importing');
      expect(channel.fortschritt, 42);
      expect(channel.nachricht, 'Videos werden geladen');
      expect(channel.videoCount, 12);
      expect(channel.createdAt, isNotNull);
      expect(channel.isImporting, isTrue);
      expect(channel.isAnalyzing, isFalse);
      expect(channel.isDone, isFalse);
      expect(channel.isFailed, isFalse);
    });

    test('Default-Werte', () {
      final channel = YouTubeChannel.fromJson({
        'id': 1,
        'kanalName': 'Test',
        'kanalUrl': 'https://www.youtube.com/@test',
      });
      expect(channel.sprache, 'de');
      expect(channel.createdBy, isNull);
      expect(channel.canEdit, isFalse);
      expect(channel.canDelete, isFalse);
      expect(channel.status, 'pending');
      expect(channel.fortschritt, 0);
      expect(channel.videoCount, 0);
      expect(channel.kanalId, isNull);
      expect(channel.createdAt, isNull);
      expect(channel.isImporting, isFalse);
      expect(channel.isAnalyzing, isFalse);
      expect(channel.isDone, isFalse);
      expect(channel.isFailed, isFalse);
    });

    test('Status-Flags', () {
      const analyzing = YouTubeChannel(
        id: 1,
        kanalName: 'A',
        kanalUrl: 'u',
        status: 'analysing',
      );
      const done = YouTubeChannel(
        id: 2,
        kanalName: 'B',
        kanalUrl: 'u',
        status: 'done',
      );
      const failed = YouTubeChannel(
        id: 3,
        kanalName: 'C',
        kanalUrl: 'u',
        status: 'failed',
      );
      expect(analyzing.isAnalyzing, isTrue);
      expect(done.isDone, isTrue);
      expect(failed.isFailed, isTrue);
      expect(done.isImporting, isFalse);
    });
  });

  group('ChannelImportStatus', () {
    test('fromJson und Fortschrittsstatus', () {
      final status = ChannelImportStatus.fromJson({
        'id': 5,
        'status': 'running',
        'fortschritt': 50,
        'nachricht': 'Läuft',
        'videoCount': 3,
      });
      expect(status.id, 5);
      expect(status.status, 'running');
      expect(status.fortschritt, 50);
      expect(status.nachricht, 'Läuft');
      expect(status.videoCount, 3);
      expect(status.isInProgress, isTrue);
      expect(status.isDone, isFalse);
      expect(status.isFailed, isFalse);
    });

    test('abgeschlossene und fehlgeschlagene Status', () {
      const done = ChannelImportStatus(id: 1, status: 'done', fortschritt: 100);
      const failed = ChannelImportStatus(id: 2, status: 'failed', fortschritt: 3);
      expect(done.isDone, isTrue);
      expect(done.isInProgress, isFalse);
      expect(failed.isFailed, isTrue);
      expect(failed.isInProgress, isFalse);
    });
  });

  group('YouTubeChannelVideo', () {
    test('fromJson mit Sprachliste als Array', () {
      final video = YouTubeChannelVideo.fromJson({
        'id': 7,
        'videoId': 'abc',
        'titel': 'Titel',
        'url': 'https://youtube.com/watch?v=abc',
        'sprache': 'en',
        'sprachen': ['en', 'de', 'fr'],
        'analyseStatus': 'assigned',
        'assignedTreeId': 10,
        'assignedTreeTitel': 'Physik',
        'konfidenz': 0.876,
        'aufrufe': '1234',
      });
      expect(video.id, 7);
      expect(video.sprache, 'en');
      expect(video.sprachen, ['en', 'de', 'fr']);
      expect(video.isAssigned, isTrue);
      expect(video.isReview, isFalse);
      expect(video.isPending, isFalse);
      expect(video.konfidenzProzent, 88);
      expect(video.aufrufe, 1234);
      expect(video.assignedTreeId, 10);
    });

    test('fromJson mit kommagetrennter Sprachliste', () {
      final video = YouTubeChannelVideo.fromJson({
        'id': 8,
        'videoId': 'def',
        'titel': 'Titel',
        'url': 'u',
        'sprache': 'pl',
        'sprachen': 'pl, de,PL',
      });
      expect(video.sprachen, ['pl', 'de']);
    });

    test('Fallback auf Original-Sprache ohne sprachen-Feld', () {
      final video = YouTubeChannelVideo.fromJson({
        'id': 9,
        'videoId': 'ghi',
        'titel': 'Titel',
        'url': 'u',
        'sprache': 'es',
      });
      expect(video.sprachen, ['es']);
      expect(video.titel, 'Titel');
    });

    test('Default-Werte und Analyse-Flags', () {
      final video = YouTubeChannelVideo.fromJson({
        'id': 10,
        'videoId': 'xyz',
        'titel': 'Unbekannt',
        'url': 'u',
        'analyseStatus': 'review',
      });
      expect(video.sprache, 'de');
      expect(video.sprachen, ['de']);
      expect(video.isReview, isTrue);
      expect(video.isAssigned, isFalse);
      expect(video.konfidenzProzent, isNull);
      expect(video.aufrufe, isNull);

      const pending = YouTubeChannelVideo(
        id: 1,
        videoId: 'v',
        titel: 't',
        url: 'u',
      );
      expect(pending.isPending, isTrue);
      const analyzing = YouTubeChannelVideo(
        id: 2,
        videoId: 'v',
        titel: 't',
        url: 'u',
        analyseStatus: 'analyzing',
      );
      expect(analyzing.isPending, isTrue);
    });
  });

  group('YouTubeChannelDetailModel', () {
    test('parst Kanal und Videos', () {
      final detail = YouTubeChannelDetailModel.fromJson({
        'channel': {
          'id': 3,
          'kanalName': 'Kanal',
          'kanalUrl': 'u',
          'sprache': 'fr',
        },
        'videos': [
          {
            'id': 1,
            'videoId': 'v1',
            'titel': 'Video 1',
            'url': 'u1',
            'sprache': 'fr',
          },
        ],
      });
      expect(detail.channel.id, 3);
      expect(detail.channel.sprache, 'fr');
      expect(detail.videos, hasLength(1));
      expect(detail.videos.first.titel, 'Video 1');
    });
  });
}
