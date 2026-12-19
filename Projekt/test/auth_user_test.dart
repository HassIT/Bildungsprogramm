import 'package:flutter_test/flutter_test.dart';
import 'package:bildungsprogramm_app/models/auth_user.dart';

void main() {
  group('AuthUser', () {
    test('DisplayName mit beiden Namen', () {
      final user = const AuthUser(
        id: '1',
        email: 'test@example.com',
        firstName: 'Max',
        lastName: 'Mustermann',
      );
      expect(user.displayName, 'Max Mustermann');
    });

    test('DisplayName nur Vorname', () {
      final user = const AuthUser(
        id: '1',
        email: 'test@example.com',
        firstName: 'Max',
      );
      expect(user.displayName, 'Max');
    });

    test('DisplayName nur Nachname', () {
      final user = const AuthUser(
        id: '1',
        email: 'test@example.com',
        lastName: 'Mustermann',
      );
      expect(user.displayName, 'Mustermann');
    });

    test('DisplayName ohne Namen', () {
      final user = const AuthUser(id: '1', email: 'test@example.com');
      expect(user.displayName, isEmpty);
    });

    test('DisplayName ignoriert leere Namen', () {
      final user = const AuthUser(
        id: '1',
        email: 'test@example.com',
        firstName: '',
        lastName: '  ',
      );
      expect(user.displayName, isEmpty);
    });

    test('Default-Role ist teilnehmer', () {
      final user = const AuthUser(id: '1', email: 'test@example.com');
      expect(user.role, 'teilnehmer');
    });

    test('verstandene Sprachen default ist Deutsch', () {
      final user = const AuthUser(id: '1', email: 'test@example.com');
      expect(user.verstandeneSprachen, ['de']);
      expect(user.toMap()['verstandeneSprachen'], ['de']);
    });

    test('toMap übernimmt mehrere verstandene Sprachen', () {
      final user = const AuthUser(
        id: '1',
        email: 'test@example.com',
        verstandeneSprachen: ['de', 'en', 'fr'],
      );
      expect(user.toMap()['verstandeneSprachen'], ['de', 'en', 'fr']);
    });

    test('toMap serialisiert korrekt', () {
      final user = const AuthUser(
        id: '1',
        email: 'test@example.com',
        firstName: 'Max',
        lastName: 'Mustermann',
        phone: '0170123456',
        role: 'admin',
        authToken: 'tok_123',
      );
      final map = user.toMap();
      expect(map['id'], '1');
      expect(map['email'], 'test@example.com');
      expect(map['firstName'], 'Max');
      expect(map['lastName'], 'Mustermann');
      expect(map['phone'], '0170123456');
      expect(map['role'], 'admin');
      expect(map['authToken'], 'tok_123');
    });
  });
}
