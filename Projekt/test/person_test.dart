import 'package:flutter_test/flutter_test.dart';
import 'package:bildungsprogramm_app/models/person.dart';

void main() {
  group('Person', () {
    test('DisplayName', () {
      final person = const Person(
        id: '1',
        firstName: 'Max',
        lastName: 'Mustermann',
      );
      expect(person.displayName, 'Max Mustermann');
    });

    test('DisplayName nur Vorname', () {
      final person = const Person(
        id: '1',
        firstName: 'Max',
        lastName: '',
      );
      expect(person.displayName, 'Max');
    });

    test('fromJson mit allen Feldern', () {
      final json = {
        'id': 'p1',
        'firstName': 'Anna',
        'lastName': 'Schmidt',
        'email': 'anna@example.com',
        'phone': '+49 170 123456',
        'dateOfBirth': '1990-05-15',
        'role': 'eltern',
        'notes': 'Test-Notiz',
      };
      final person = Person.fromJson(json);
      expect(person.id, 'p1');
      expect(person.firstName, 'Anna');
      expect(person.lastName, 'Schmidt');
      expect(person.email, 'anna@example.com');
      expect(person.phone, '+49 170 123456');
      expect(person.dateOfBirth, isNotNull);
      expect(person.dateOfBirth!.year, 1990);
      expect(person.role, 'eltern');
      expect(person.notes, 'Test-Notiz');
    });

    test('fromJson mit Family-Mitgliedern', () {
      final json = {
        'id': 'p1',
        'firstName': 'Max',
        'lastName': 'M.',
        'children': [
          {'id': 'c1', 'firstName': 'Tim', 'lastName': 'M.'},
        ],
        'parents': [
          {'id': 'p2', 'firstName': 'Lisa', 'lastName': 'M.'},
        ],
      };
      final person = Person.fromJson(json);
      expect(person.children, hasLength(1));
      expect(person.children.first.firstName, 'Tim');
      expect(person.parents, hasLength(1));
      expect(person.parents.first.firstName, 'Lisa');
    });

    test('fromJson mit Registrierungen', () {
      final json = {
        'id': 'p1',
        'firstName': 'Max',
        'lastName': 'M.',
        'registrations': [
          {
            'id': 'r1',
            'eventId': 'e1',
            'eventTitle': 'Bastelnachmittag',
            'status': 'angemeldet',
          },
        ],
      };
      final person = Person.fromJson(json);
      expect(person.registrations, hasLength(1));
      expect(person.registrations.first.eventTitle, 'Bastelnachmittag');
    });

    test('Default-Role ist teilnehmer', () {
      final person = const Person(id: '1', firstName: 'Max', lastName: 'M.');
      expect(person.role, 'teilnehmer');
    });
  });

  group('FamilyMember', () {
    test('DisplayName', () {
      final member = const FamilyMember(
        id: 'f1',
        firstName: 'Tim',
        lastName: 'Mustermann',
      );
      expect(member.displayName, 'Tim Mustermann');
    });

    test('DisplayName ohne Nachname', () {
      final member = const FamilyMember(
        id: 'f1',
        firstName: 'Tim',
        lastName: '',
      );
      expect(member.displayName, 'Tim');
    });

    test('fromJson', () {
      final json = {
        'id': 'f1',
        'firstName': 'Tim',
        'lastName': 'M.',
        'relationshipType': 'kind',
        'dateOfBirth': '2015-03-10',
        'email': 'parent@example.com',
      };
      final member = FamilyMember.fromJson(json);
      expect(member.id, 'f1');
      expect(member.firstName, 'Tim');
      expect(member.relationshipType, 'kind');
      expect(member.dateOfBirth, isNotNull);
      expect(member.email, 'parent@example.com');
    });
  });

  group('PersonRegistration', () {
    test('fromJson', () {
      final json = {
        'id': 'r1',
        'eventId': 'e1',
        'eventTitle': 'Workshop',
        'status': 'angemeldet',
        'startTime': '2026-12-20T10:00:00',
      };
      final reg = PersonRegistration.fromJson(json);
      expect(reg.id, 'r1');
      expect(reg.eventId, 'e1');
      expect(reg.eventTitle, 'Workshop');
      expect(reg.status, 'angemeldet');
      expect(reg.startTime, isNotNull);
    });

    test('Default-Status ist angemeldet', () {
      final reg = const PersonRegistration(
        id: 'r1',
        eventId: 'e1',
        eventTitle: 'Test',
      );
      expect(reg.status, 'angemeldet');
    });
  });
}
