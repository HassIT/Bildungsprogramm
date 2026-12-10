import 'package:flutter_test/flutter_test.dart';
import 'package:bildungsprogramm_app/models/course_event.dart';

void main() {
  group('CourseEvent', () {
    test('fromJson mit allen Feldern', () {
      final json = {
        'id': 'evt1',
        'title': 'Bastel-Afternoon',
        'courseId': 'c1',
        'startTime': '2026-09-15T14:00:00',
        'maxParticipants': 15,
        'registeredCount': 6,
        'status': 'geplant',
        'location': 'Raum 301',
        'description': 'Kreatives Basteln',
      };
      final event = CourseEvent.fromJson(json);
      expect(event.id, 'evt1');
      expect(event.title, 'Bastel-Afternoon');
      expect(event.courseId, 'c1');
      expect(event.startTime, isNotNull);
      expect(event.maxParticipants, 15);
      expect(event.registeredCount, 6);
      expect(event.status, 'geplant');
      expect(event.location, 'Raum 301');
      expect(event.description, 'Kreatives Basteln');
    });

    test('utilisation berechnet korrekten Wert', () {
      final event = CourseEvent(
        id: 'evt1',
        title: 'Test',
        courseId: 'c1',
        startTime: DateTime(2026, 9, 15, 14),
        maxParticipants: 15,
        registeredCount: 10,
      );
      expect(event.utilisation, closeTo(0.667, 0.001));
    });

    test('utilisation bei 0 Teilnehmern', () {
      final event = CourseEvent(
        id: 'evt1',
        title: 'Test',
        courseId: 'c1',
        startTime: DateTime(2026, 9, 15, 14),
        maxParticipants: 15,
        registeredCount: 0,
      );
      expect(event.utilisation, closeTo(0.0, 0.001));
    });

    test('utilisation bei vollen Kurs', () {
      final event = CourseEvent(
        id: 'evt1',
        title: 'Test',
        courseId: 'c1',
        startTime: DateTime(2026, 9, 15, 14),
        maxParticipants: 10,
        registeredCount: 10,
      );
      expect(event.utilisation, closeTo(1.0, 0.001));
    });

    test('utilisation bei mehr als Kapazität (geclamp auf 1.0)', () {
      final event = CourseEvent(
        id: 'evt1',
        title: 'Test',
        courseId: 'c1',
        startTime: DateTime(2026, 9, 15, 14),
        maxParticipants: 10,
        registeredCount: 15,
      );
      expect(event.utilisation, closeTo(1.0, 0.001));
    });

    test('utilisation bei maxParticipants 0', () {
      final event = CourseEvent(
        id: 'evt1',
        title: 'Test',
        courseId: 'c1',
        startTime: DateTime(2026, 9, 15, 14),
        maxParticipants: 0,
        registeredCount: 5,
      );
      expect(event.utilisation, 0.0);
    });

    test('Default-Werte', () {
      final event = CourseEvent(
        id: 'evt1',
        title: 'Test',
        courseId: 'c1',
        startTime: DateTime(2026, 9, 15, 14),
        maxParticipants: 0,
        registeredCount: 0,
      );
      expect(event.status, 'geplant');
      expect(event.location, isNull);
      expect(event.description, isNull);
      expect(event.utilisation, closeTo(0.0, 0.001));
    });

    test('Status ist geplant/aktiv/abgesagt via status-String', () {
      final eventPlanned = CourseEvent(
        id: 'evt1',
        title: 'Test',
        courseId: 'c1',
        startTime: DateTime(2026, 9, 15, 14),
      );
      expect(eventPlanned.status, 'geplant');

      final eventActive = CourseEvent(
        id: 'evt1',
        title: 'Test',
        courseId: 'c1',
        startTime: DateTime(2026, 9, 15, 14),
        status: 'aktiv',
      );
      expect(eventActive.status, 'aktiv');

      final eventCancelled = CourseEvent(
        id: 'evt1',
        title: 'Test',
        courseId: 'c1',
        startTime: DateTime(2026, 9, 15, 14),
        status: 'abgesagt',
      );
      expect(eventCancelled.status, 'abgesagt');
    });

    test('isUpcoming und hasCoordinates', () {
      final futureEvent = CourseEvent(
        id: 'evt1',
        title: 'Test',
        courseId: 'c1',
        startTime: DateTime(2030, 9, 15, 14),
        latitude: 52.52,
        longitude: 13.405,
      );
      expect(futureEvent.isUpcoming, isTrue);
      expect(futureEvent.hasCoordinates, isTrue);
    });

    test('place gibt Adresse oder Ort zurück', () {
      final withAddress = CourseEvent(
        id: 'evt1',
        title: 'Test',
        courseId: 'c1',
        address: 'Hauptstr. 1, 12345 Berlin',
        location: 'Raum 301',
      );
      expect(withAddress.place, 'Hauptstr. 1, 12345 Berlin');

      final withLocation = CourseEvent(
        id: 'evt1',
        title: 'Test',
        courseId: 'c1',
        location: 'Raum 301',
      );
      expect(withLocation.place, 'Raum 301');
    });
  });
}
