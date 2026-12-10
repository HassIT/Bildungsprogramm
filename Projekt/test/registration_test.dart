import 'package:flutter_test/flutter_test.dart';
import 'package:bildungsprogramm_app/models/registration.dart';

void main() {
  group('Registration', () {
    test('fromJson mit allen Feldern', () {
      final json = {
        'id': 'r1',
        'personId': 'p1',
        'eventId': 'e1',
        'status': 'angemeldet',
        'personName': 'Max M.',
        'eventTitle': 'Bastelnachmittag',
        'startTime': '2026-12-15T14:00:00',
        'notes': 'Bitte Materialien mitbringen',
        'registeredAt': '2026-12-01T09:00:00',
      };
      final reg = Registration.fromJson(json);
      expect(reg.id, 'r1');
      expect(reg.personId, 'p1');
      expect(reg.eventId, 'e1');
      expect(reg.personName, 'Max M.');
      expect(reg.eventTitle, 'Bastelnachmittag');
      expect(reg.startTime, isNotNull);
      expect(reg.registeredAt, isNotNull);
      expect(reg.notes, 'Bitte Materialien mitbringen');
    });

    test('Default-Status', () {
      final reg = const Registration(
        id: 'r1',
        personId: 'p1',
        eventId: 'e1',
      );
      expect(reg.status, 'angemeldet');
    });

    test('Null-Felder werden korrekt behandelt', () {
      final json = {
        'id': 'r1',
        'personId': 'p1',
        'eventId': 'e1',
      };
      final reg = Registration.fromJson(json);
      expect(reg.personName, isNull);
      expect(reg.eventTitle, isNull);
      expect(reg.startTime, isNull);
      expect(reg.notes, isNull);
      expect(reg.registeredAt, isNull);
    });
  });

  group('Feedback', () {
    test('fromJson mit allen Feldern', () {
      final json = {
        'id': 'fb1',
        'personId': 'p1',
        'courseId': 'c1',
        'eventId': 'e1',
        'rating': 5,
        'comment': 'Super Kurs!',
        'personName': 'Max M.',
        'courseName': 'Kreatives Gestalten',
        'createdAt': '2026-12-15T16:00:00',
      };
      final fb = Feedback.fromJson(json);
      expect(fb.id, 'fb1');
      expect(fb.personId, 'p1');
      expect(fb.courseId, 'c1');
      expect(fb.eventId, 'e1');
      expect(fb.rating, 5);
      expect(fb.comment, 'Super Kurs!');
      expect(fb.personName, 'Max M.');
      expect(fb.courseName, 'Kreatives Gestalten');
      expect(fb.createdAt, isNotNull);
    });

    test('Default-Werte', () {
      final fb = const Feedback(
        id: 'fb1',
        personId: 'p1',
        courseId: 'c1',
      );
      expect(fb.rating, 0);
      expect(fb.comment, isNull);
      expect(fb.personName, isNull);
      expect(fb.courseName, isNull);
      expect(fb.eventId, isNull);
      expect(fb.createdAt, isNull);
    });
  });
}
