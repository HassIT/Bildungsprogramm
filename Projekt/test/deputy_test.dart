import 'package:flutter_test/flutter_test.dart';

import 'package:bildungsprogramm_app/models/auth_user.dart';
import 'package:bildungsprogramm_app/models/models.dart';

void main() {
  group('Stellvertreter-Modelle', () {
    test('DeputyOverview parst Barcode, Stellvertreter und Buchungen', () {
      final overview = DeputyOverview.fromJson({
        'barcodeCode': 'BDP-A1B2-C3D4',
        'deputiesEnabled': true,
        'deputies': [
          {
            'id': 'd1',
            'displayName': 'Test User',
            'deputyUserId': 1,
            'barcodeCode': 'BDP-6B86-B273',
            'scope': 'event',
            'eventId': 'e1',
            'eventTitle': 'Testtermin',
            'createdAt': '2026-12-16 14:00:00',
          },
          {
            'id': 'd2',
            'displayName': 'Admin User',
            'deputyUserId': 3,
            'scope': 'all',
          },
        ],
        'represented': [
          {
            'linkId': 'l1',
            'userId': 1,
            'displayName': 'Test User',
            'scope': 'all',
            'enabled': true,
          },
        ],
        'bookings': {
          'events': [
            {
              'id': 'r1',
              'eventId': 'e1',
              'eventTitle': 'Testtermin',
              'representedUserId': 1,
              'representedName': 'Test User',
              'startTime': '2026-12-20 10:00:00',
              'status': 'angemeldet',
            },
          ],
          'courses': [
            {
              'id': 'b1',
              'courseId': 'c1',
              'courseName': 'Bewegung und Sport',
              'representedUserId': 1,
              'representedName': 'Test User',
              'status': 'gebucht',
            },
          ],
        },
      });

      expect(overview.barcodeCode, 'BDP-A1B2-C3D4');
      expect(overview.deputiesEnabled, isTrue);
      expect(overview.deputies, hasLength(2));
      expect(overview.deputies.first.scopeLabel, 'Nur „Testtermin“');
      expect(overview.deputies.last.scopeLabel, 'Alle Termine');
      expect(overview.represented.single.enabled, isTrue);
      expect(overview.eventBookings.single.eventTitle, 'Testtermin');
      expect(overview.courseBookings.single.courseName, 'Bewegung und Sport');
    });

    test('AuthUser speichert Barcode und Regelungsstatus', () {
      const user = AuthUser(
        id: '3',
        email: 'admin@bildungsprogramm.local',
        barcodeCode: 'BDP-4E07-4085',
        deputiesEnabled: false,
      );
      expect(user.barcodeCode, 'BDP-4E07-4085');
      expect(user.deputiesEnabled, isFalse);
      expect(user.toMap()['barcodeCode'], 'BDP-4E07-4085');
    });
  });
}
