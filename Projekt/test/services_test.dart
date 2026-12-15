import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bildungsprogramm_app/services/services.dart';

/// Liefert vorgefertigte JSON-Antworten und zeichnet ausgehende Requests auf.
class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.responses);

  final Map<String, Object?> responses;
  final List<RequestOptions> requests = [];

  static String _key(RequestOptions options) => '${options.method} ${options.path}';

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final body = responses[_key(options)] ?? responses[options.path] ?? {'data': null};
    return ResponseBody.fromString(
      jsonEncode(body),
      200,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

ApiClient _clientWith(Map<String, Object?> responses) {
  final dio = Dio(BaseOptions(baseUrl: 'http://test.local'));
  final adapter = _FakeAdapter(responses);
  dio.httpClientAdapter = adapter;
  return ApiClient(dio: dio);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('CourseService', () {
    test('fetchCourses parst Liste', () async {
      final client = _clientWith({
        'GET /api/courses': {
          'data': [
            {'id': 'c1', 'name': 'Kurs A', 'status': 'aktiv'},
          ],
        },
      });
      final courses = await CourseService(client).fetchCourses();
      expect(courses, hasLength(1));
      expect(courses.first.name, 'Kurs A');
    });

    test('create sendet POST und liefert Kurs', () async {
      final client = _clientWith({
        'POST /api/courses': {
          'data': {'id': 'c2', 'name': 'Neuer Kurs', 'status': 'entwurf'},
        },
      });
      final course = await CourseService(client).create({'name': 'Neuer Kurs'});
      expect(course.id, 'c2');
      expect(course.status, 'entwurf');
    });

    test('update sendet PATCH', () async {
      final client = _clientWith({
        'PATCH /api/courses/c3': {
          'data': {'id': 'c3', 'name': 'Geändert', 'status': 'aktiv'},
        },
      });
      final course = await CourseService(client).update('c3', {'name': 'Geändert'});
      expect(course.name, 'Geändert');
    });

    test('fetchCourse lädt Detail', () async {
      final client = _clientWith({
        'GET /api/courses/c1': {
          'data': {'id': 'c1', 'name': 'Kurs A', 'status': 'aktiv'},
        },
      });
      final course = await CourseService(client).fetchCourse('c1');
      expect(course.id, 'c1');
    });

    test('delete ruft DELETE auf', () async {
      final client = _clientWith({'DELETE /api/courses/c1': {'data': null}});
      await CourseService(client).delete('c1');
    });
  });

  group('BookingService', () {
    test('book liefert CourseBooking', () async {
      final client = _clientWith({
        'POST /api/bookings/c1': {
          'data': {
            'id': 'b1',
            'courseId': 'c1',
            'courseName': 'Kurs A',
            'status': 'gebucht',
          },
        },
      });
      final booking = await BookingService(client).book('c1');
      expect(booking.courseId, 'c1');
      expect(booking.status, 'gebucht');
    });

    test('fetchMine parst Liste', () async {
      final client = _clientWith({
        'GET /api/bookings': {
          'data': [
            {'id': 'b1', 'courseId': 'c1', 'courseName': 'Kurs A'},
          ],
        },
      });
      final bookings = await BookingService(client).fetchMine();
      expect(bookings, hasLength(1));
      expect(bookings.first.courseName, 'Kurs A');
    });

    test('cancel ruft DELETE auf', () async {
      final client = _clientWith({'DELETE /api/bookings/c1': {'data': null}});
      await BookingService(client).cancel('c1');
    });
  });

  group('EventService', () {
    test('fetchEvents parst Liste', () async {
      final client = _clientWith({
        'GET /api/events': {
          'data': [
            {'id': 'e1', 'title': 'Termin', 'courseId': 'c1'},
          ],
        },
      });
      final events = await EventService(client).fetchEvents();
      expect(events, hasLength(1));
      expect(events.first.title, 'Termin');
    });

    test('fetchEvent lädt Detail', () async {
      final client = _clientWith({
        'GET /api/events/e1': {
          'data': {'id': 'e1', 'title': 'Termin', 'courseId': 'c1'},
        },
      });
      final event = await EventService(client).fetchEvent('e1');
      expect(event.id, 'e1');
    });

    test('create sendet POST und liefert Event', () async {
      final client = _clientWith({
        'POST /api/events': {
          'data': {
            'id': 'e1',
            'title': 'Termin',
            'courseId': 'c1',
            'status': 'geplant',
          },
        },
      });
      final event = await EventService(client).create({'title': 'Termin'});
      expect(event.id, 'e1');
      expect(event.title, 'Termin');
    });

    test('update sendet PATCH', () async {
      final client = _clientWith({
        'PATCH /api/events/e1': {
          'data': {'id': 'e1', 'title': 'Neu', 'courseId': 'c1'},
        },
      });
      final event = await EventService(client).update('e1', {'title': 'Neu'});
      expect(event.title, 'Neu');
    });

    test('delete ruft DELETE auf', () async {
      final client = _clientWith({'DELETE /api/events/e1': {'data': null}});
      await EventService(client).delete('e1');
    });

    test('searchAddress liefert Geocoding-Treffer', () async {
      final client = _clientWith({
        'GET /api/geocode': {
          'data': [
            {
              'displayName': 'Alexanderplatz, Berlin, Deutschland',
              'latitude': 52.521981,
              'longitude': 13.413636,
              'category': 'place',
              'type': 'square',
            },
          ],
        },
      });
      final results = await EventService(client).searchAddress('Alexanderplatz Berlin');
      expect(results, hasLength(1));
      expect(results.first.displayName, contains('Alexanderplatz'));
      expect(results.first.latitude, closeTo(52.522, 0.001));
      expect(results.first.longitude, closeTo(13.414, 0.001));
    });
  });

  group('PersonService', () {
    test('fetchPersons parst Liste', () async {
      final client = _clientWith({
        'GET /api/persons': {
          'data': [
            {'id': 'p1', 'firstName': 'Erika', 'lastName': 'Musterfrau'},
          ],
        },
      });
      final persons = await PersonService(client).fetchPersons();
      expect(persons, hasLength(1));
      expect(persons.first.displayName, 'Erika Musterfrau');
    });

    test('fetchPerson lädt Detail', () async {
      final client = _clientWith({
        'GET /api/persons/p1': {
          'data': {'id': 'p1', 'firstName': 'Erika', 'lastName': 'Musterfrau'},
        },
      });
      final person = await PersonService(client).fetchPerson('p1');
      expect(person.id, 'p1');
    });

    test('create sendet POST und liefert Person', () async {
      final client = _clientWith({
        'POST /api/persons': {
          'data': {
            'id': 'p1',
            'firstName': 'Erika',
            'lastName': 'Musterfrau',
            'role': 'eltern',
          },
        },
      });
      final person = await PersonService(client).create({'firstName': 'Erika'});
      expect(person.displayName, 'Erika Musterfrau');
      expect(person.role, 'eltern');
    });

    test('update sendet PATCH', () async {
      final client = _clientWith({
        'PATCH /api/persons/p1': {
          'data': {'id': 'p1', 'firstName': 'Erika', 'lastName': 'Neu'},
        },
      });
      final person = await PersonService(client).update('p1', {'lastName': 'Neu'});
      expect(person.lastName, 'Neu');
    });

    test('delete ruft DELETE auf', () async {
      final client = _clientWith({'DELETE /api/persons/p1': {'data': null}});
      await PersonService(client).delete('p1');
    });
  });
}
