import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:bildungsprogramm_app/models/event_booking.dart';
import 'package:bildungsprogramm_app/models/learning_group.dart';
import 'package:bildungsprogramm_app/models/programme_stats.dart';
import 'package:bildungsprogramm_app/models/erklaervideo.dart';

void main() {
  group('ProgrammeStats', () {
    test('fromJson parst Kennzahlen und Feedback', () {
      final stats = ProgrammeStats.fromJson({
        'courses': 4,
        'upcomingEvents': 2,
        'persons': 10,
        'treeNodes': 65,
        'videos': 1833,
        'notes': 7,
        'registrations': 12,
        'feedback': {'count': 5, 'averageRating': 4.2},
      });
      expect(stats.courses, 4);
      expect(stats.upcomingEvents, 2);
      expect(stats.persons, 10);
      expect(stats.treeNodes, 65);
      expect(stats.videos, 1833);
      expect(stats.notes, 7);
      expect(stats.registrations, 12);
      expect(stats.feedback?.count, 5);
      expect(stats.feedback?.averageRating, 4.2);
    });

    test('Defaults ohne Feedback', () {
      final stats = ProgrammeStats.fromJson({});
      expect(stats.courses, 0);
      expect(stats.feedback, isNull);
    });
  });

  group('EventBookingState', () {
    test('fromJson und Status-Flags', () {
      final confirmed = EventBookingState.fromJson({
        'eventId': 'e1',
        'registered': true,
        'status': 'bestaetigt',
        'registrationId': 'r1',
      });
      expect(confirmed.registered, isTrue);
      expect(confirmed.isConfirmed, isTrue);
      expect(confirmed.isWaitlisted, isFalse);
      expect(confirmed.registrationId, 'r1');

      final waitlisted = EventBookingState.fromJson({
        'eventId': 'e2',
        'registered': 1,
        'status': 'warteliste',
      });
      expect(waitlisted.registered, isTrue);
      expect(waitlisted.isWaitlisted, isTrue);
      expect(waitlisted.isConfirmed, isFalse);
    });
  });

  group('LearningGroup', () {
    test('fromJson parst Gruppe und Mitglieder', () {
      final group = LearningGroup.fromJson({
        'id': 'g1',
        'name': 'Mathe',
        'description': 'Beschreibung',
        'ownerUserId': 7,
        'memberCount': 2,
        'isOwner': true,
        'createdAt': '2026-12-01T10:00:00',
        'members': [
          {
            'groupId': 'g1',
            'userId': 7,
            'role': 'owner',
            'firstName': 'Max',
            'lastName': 'Muster',
          },
          {
            'groupId': 'g1',
            'userId': 8,
            'role': 'member',
            'email': 'b@example.com',
          },
        ],
      });
      expect(group.id, 'g1');
      expect(group.name, 'Mathe');
      expect(group.ownerUserId, 7);
      expect(group.memberCount, 2);
      expect(group.isOwner, isTrue);
      expect(group.members, hasLength(2));
      expect(group.members.first.isOwner, isTrue);
      expect(group.members.first.displayName, 'Max Muster');
      expect(group.members[1].isOwner, isFalse);
      expect(group.members[1].displayName, 'b@example.com');
    });

    test('displayName-Fallback auf Benutzer-ID', () {
      const member = LearningGroupMember(
        groupId: 'g1',
        userId: 9,
        role: 'member',
      );
      expect(member.displayName, 'Benutzer 9');
    });
  });

  group('Erklärvideo-Modelle', () {
    test('PickedFile Größenformatierung', () {
      final file = PickedFile(
        name: 'a.png',
        bytes: Uint8List(2048),
        mimeType: 'image/png',
      );
      expect(file.size, 2048);
      expect(file.formattedSize, '2 KB');

      final big = PickedFile(
        name: 'b.mp4',
        bytes: Uint8List(2 * 1024 * 1024),
        mimeType: 'video/mp4',
      );
      expect(big.formattedSize, '2.0 MB');

      final small = PickedFile(
        name: 'c.txt',
        bytes: Uint8List(10),
        mimeType: 'text/plain',
      );
      expect(small.formattedSize, '10 B');
    });

    test('Erklaervideo fromJson', () {
      final video = Erklaervideo.fromJson({
        'id': 3,
        'schedulerId': 5,
        'titel': 'Titel',
        'prompt': 'Prompt',
        'dateiname': 'video.mp4',
        'dauerSekunden': 12.5,
        'groesseBytes': 1024,
        'breite': 1920,
        'hoehe': 1080,
        'createdAt': '2026-12-01T10:00:00',
      });
      expect(video.id, 3);
      expect(video.titel, 'Titel');
      expect(video.mimeType, 'video/mp4');
      expect(video.dauerSekunden, 12.5);
      expect(video.breite, 1920);
      expect(video.createdAt, isNotNull);
    });

    test('SchedulerTask Status-Flags und Ergebnis', () {
      final task = SchedulerTask.fromJson({
        'id': 1,
        'status': 'running',
        'fortschritt': 50,
        'ergebnis': {
          'id': 2,
          'titel': 'Ergebnis',
          'dateiname': 'out.mp4',
        },
      });
      expect(task.isActive, isTrue);
      expect(task.isDone, isFalse);
      expect(task.isFailed, isFalse);
      expect(task.ergebnis?.titel, 'Ergebnis');

      const done = SchedulerTask(id: 2, status: 'done', fortschritt: 100);
      expect(done.isDone, isTrue);
      expect(done.isActive, isFalse);
      const failed = SchedulerTask(id: 3, status: 'cancelled', fortschritt: 0);
      expect(failed.isFailed, isTrue);
      const queued = SchedulerTask(id: 4, status: 'queued', fortschritt: 0);
      expect(queued.isActive, isTrue);
    });
  });
}
