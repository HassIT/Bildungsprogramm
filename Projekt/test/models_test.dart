import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:bildungsprogramm_app/models/models.dart';
import 'package:bildungsprogramm_app/utils/utils.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('de_DE');
  });

  group('Modelle', () {
    test('Course parst API-JSON inkl. verschachtelter Daten', () {
      final course = Course.fromJson({
        'id': 'abc',
        'name': 'Kreatives Gestalten',
        'description': 'Malen und Basteln',
        'category': 'kunst',
        'targetGroup': 'alle',
        'maxParticipants': 15,
        'minAge': 4,
        'maxAge': 100,
        'status': 'geplant',
        'eventCount': 2,
        'events': [
          {
            'id': 'e1',
            'title': 'Bastel-Afternoon',
            'courseId': 'abc',
            'startTime': '2026-09-15T14:00:00.000Z',
            'maxParticipants': 15,
            'registeredCount': 6,
            'status': 'geplant',
          },
        ],
        'materials': [
          {'id': 'm1', 'title': 'Material-Liste', 'materialType': 'dokument'},
        ],
        'feedback': {'count': 2, 'averageRating': 4.5},
        'bookingCount': 3,
        'bookedByMe': true,
      });

      expect(course.name, 'Kreatives Gestalten');
      expect(course.isActive, isTrue);
      expect(course.events, hasLength(1));
      expect(course.events.first.utilisation, closeTo(0.4, 0.001));
      expect(course.materials, hasLength(1));
      expect(course.feedback?.averageRating, 4.5);
      expect(course.bookingCount, 3);
      expect(course.bookedByMe, isTrue);
    });

    test('CourseBooking parst Buchungs-JSON', () {
      final booking = CourseBooking.fromJson({
        'id': 'b1',
        'courseId': 'c1',
        'courseName': 'Kreatives Gestalten',
        'status': 'gebucht',
        'createdAt': '2026-12-10T10:00:00.000Z',
      });

      expect(booking.id, 'b1');
      expect(booking.courseId, 'c1');
      expect(booking.courseName, 'Kreatives Gestalten');
      expect(booking.status, 'gebucht');
      expect(booking.createdAt, isNotNull);
    });

    test('KnowledgeNode parst Kinder, Videos und Notizen', () {
      final node = KnowledgeNode.fromJson({
        'id': 11,
        'parentId': 10,
        'titel': 'Mechanik',
        'detailgrad': 2,
        'status': 'geprueft',
        'childCount': 2,
        'videoCount': 1,
        'noteCount': 1,
        'children': [
          {'id': 12, 'titel': 'Newtonsche Gesetze', 'detailgrad': 3},
        ],
        'videos': [
          {
            'id': 1,
            'treeId': 11,
            'videoId': 'abc',
            'titel': 'Mechanik erklärt',
            'kanal': 'Learn2B',
            'url': 'https://youtube.com/watch?v=abc',
          },
        ],
        'notes': [
          {
            'noteId': 'CN01',
            'treeId': 11,
            'autor': 'Max',
            'notizText': 'Guter Überblick',
            'verifiziert': true,
          },
        ],
      });

      expect(node.id, 11);
      expect(node.isVerified, isTrue);
      expect(node.children, hasLength(1));
      expect(node.videos.first.kanal, 'Learn2B');
      expect(node.notes.first.verifiziert, isTrue);
    });
  });

  group('Formatierung', () {
    test('Datum und Dauer', () {
      final date = DateTime(2026, 9, 15, 14, 30);
      expect(Fmt.date(date), '15.09.2026');
      expect(Fmt.time(date), '14:30');
      expect(Fmt.duration(90), '1 Std. 30 Min.');
      expect(Fmt.duration(45), '45 Min.');
    });

    test('Status-Labels', () {
      expect(Fmt.statusLabel('in_pruefung'), 'In Prüfung');
      expect(Fmt.statusLabel('geprueft'), 'Geprüft');
      expect(Fmt.statusLabel('warteliste'), 'Warteliste');
    });

    test('Alter berechnen', () {
      final birthday = DateTime(2016, 5, 10);
      expect(Fmt.age(birthday, today: DateTime(2026, 5, 9)), '9 J.');
      expect(Fmt.age(birthday, today: DateTime(2026, 5, 10)), '10 J.');
    });
  });
}
