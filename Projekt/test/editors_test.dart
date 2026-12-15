import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bildungsprogramm_app/models/models.dart';
import 'package:bildungsprogramm_app/services/auth_provider.dart';
import 'package:bildungsprogramm_app/services/auth_service.dart';
import 'package:bildungsprogramm_app/services/services.dart';
import 'package:bildungsprogramm_app/widgets/widgets.dart';

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.responses);

  final Map<String, Object?> responses;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final body = responses['${options.method} ${options.path}'] ??
        responses[options.path] ??
        {'data': null};
    return ResponseBody.fromString(
      jsonEncode(body),
      200,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  bool called(String method, String path) =>
      requests.any((r) => r.method == method && r.path == path);

  @override
  void close({bool force = false}) {}
}

ApiClient _client(_FakeAdapter adapter) {
  final dio = Dio(BaseOptions(baseUrl: 'http://test.local'));
  dio.httpClientAdapter = adapter;
  return ApiClient(dio: dio);
}

/// Baut eine Host-App mit einem Button, der [onPressed] ausführt.
Widget _host(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Kurs-Editor legt einen neuen Kurs an', (tester) async {
    final adapter = _FakeAdapter({
      'POST /api/courses': {
        'data': {'id': 'c1', 'name': 'Widget-Kurs', 'status': 'aktiv'},
      },
    });
    final client = _client(adapter);

    await tester.pumpWidget(
      Provider<CourseService>.value(
        value: CourseService(client),
        child: _host(
          Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => showCourseEditor(context),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Neuen Kurs anlegen'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), 'Widget-Kurs');
    await tester.tap(find.text('Speichern'));
    await tester.pumpAndSettle();

    expect(adapter.called('POST', '/api/courses'), isTrue);
    expect(find.text('Neuen Kurs anlegen'), findsNothing);
  });

  testWidgets('Kurs-Editor prüft neue Kategorie sofort und speichert sie', (tester) async {
    final adapter = _FakeAdapter({
      'GET /api/course-categories': {
        'data': [
          {'id': 1, 'name': 'allgemein', 'status': 'geprueft', 'courseCount': 3},
          {'id': 2, 'name': 'musik', 'status': 'geprueft', 'courseCount': 1},
        ],
      },
      'GET /api/course-categories/check': {
        'data': {
          'name': 'malen',
          'exists': false,
          'status': null,
          'category': null,
        },
      },
      'POST /api/courses': {
        'data': {'id': 'c2', 'name': 'Malkurs', 'category': 'malen', 'status': 'entwurf'},
      },
    });
    final client = _client(adapter);

    await tester.pumpWidget(
      Provider<CourseService>.value(
        value: CourseService(client),
        child: _host(
          Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => showCourseEditor(context),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Neuen Kurs anlegen'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'Malkurs');

    // Kategorie "Neue Kategorie …" auswählen.
    await tester.tap(find.byType(DropdownButtonFormField<String>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Neue Kategorie …').last);
    await tester.pumpAndSettle();

    final newCategoryField = find.widgetWithText(TextFormField, 'Neue Kategorie *');
    await tester.enterText(newCategoryField, 'malen');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(adapter.called('GET', '/api/course-categories/check'), isTrue);
    expect(
      find.textContaining('Neue Kategorie – wird beim Speichern zur Prüfung markiert'),
      findsOneWidget,
    );

    await tester.ensureVisible(find.text('Speichern'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Speichern'));
    await tester.pumpAndSettle();

    expect(adapter.called('POST', '/api/courses'), isTrue);
    final post = adapter.requests.lastWhere((r) => r.method == 'POST');
    final body = post.data as Map<String, dynamic>;
    expect(body['name'], 'Malkurs');
    expect(body['category'], 'malen');
    expect(find.text('Neuen Kurs anlegen'), findsNothing);
  });

  testWidgets('Event-Editor zerlegt Adresse auch ohne Ort', (tester) async {
    final adapter = _FakeAdapter({
      'GET /api/courses': {
        'data': [
          {'id': 'c1', 'name': 'Kurs A'},
        ],
      },
    });
    final client = _client(adapter);
    final event = CourseEvent(
      id: 'e1',
      title: 'Test Fick',
      courseId: 'c1',
      address: 'Oskarstrasse 3, 22047',
      startTime: DateTime(2026, 12, 15, 13, 42),
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<CourseService>.value(value: CourseService(client)),
          Provider<EventService>.value(value: EventService(client)),
        ],
        child: _host(
          Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => showEventEditor(context, initial: event),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(TextFormField, 'Oskarstrasse'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, '3'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, '22047'), findsOneWidget);
  });

  testWidgets('Personen-Editor legt eine Person an', (tester) async {
    final adapter = _FakeAdapter({
      'POST /api/persons': {
        'data': {'id': 'p1', 'firstName': 'Erika', 'lastName': 'Musterfrau'},
      },
    });
    final client = _client(adapter);

    await tester.pumpWidget(
      Provider<PersonService>.value(
        value: PersonService(client),
        child: _host(
          Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => showPersonEditor(context),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Neue Person anlegen'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), 'Erika');
    await tester.enterText(find.byType(TextField).at(1), 'Musterfrau');
    await tester.tap(find.text('Speichern'));
    await tester.pumpAndSettle();

    expect(adapter.called('POST', '/api/persons'), isTrue);
    expect(find.text('Neue Person anlegen'), findsNothing);
  });

  testWidgets('Event-Editor speichert Änderungen (PATCH)', (tester) async {
    final adapter = _FakeAdapter({
      'GET /api/courses': {
        'data': [
          {'id': 'c1', 'name': 'Kurs A'},
        ],
      },
      'PATCH /api/events/e1': {
        'data': {'id': 'e1', 'title': 'Termin', 'courseId': 'c1'},
      },
    });
    final client = _client(adapter);
    final event = CourseEvent(
      id: 'e1',
      title: 'Termin',
      courseId: 'c1',
      startTime: DateTime(2026, 12, 20, 10),
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<CourseService>.value(value: CourseService(client)),
          Provider<EventService>.value(value: EventService(client)),
        ],
        child: _host(
          Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => showEventEditor(context, initial: event),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Termin pflegen'), findsOneWidget);

    await tester.ensureVisible(find.text('Speichern'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Speichern'));
    await tester.pumpAndSettle();

    expect(adapter.called('PATCH', '/api/events/e1'), isTrue);
  });

  testWidgets('Event-Editor ermittelt Koordinaten aus der Adresse', (tester) async {
    final adapter = _FakeAdapter({
      'GET /api/courses': {
        'data': [
          {'id': 'c1', 'name': 'Kurs A'},
        ],
      },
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
      'PATCH /api/events/e1': {
        'data': {'id': 'e1', 'title': 'Termin', 'courseId': 'c1'},
      },
    });
    final client = _client(adapter);
    final event = CourseEvent(
      id: 'e1',
      title: 'Termin',
      courseId: 'c1',
      address: 'Schule am Park, Karl-Tauchnitz-Straße 12, 04107 Leipzig',
      startTime: DateTime(2026, 12, 20, 10),
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<CourseService>.value(value: CourseService(client)),
          Provider<EventService>.value(value: EventService(client)),
        ],
        child: _host(
          Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => showEventEditor(context, initial: event),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    // Bestehende Adresse wird in Straße/Hausnr./PLZ/Ort zerlegt.
    expect(find.widgetWithText(TextFormField, 'Karl-Tauchnitz-Straße'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, '12'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, '04107'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Leipzig'), findsOneWidget);
    // Koordinaten sind keine sichtbaren Formularfelder mehr.
    expect(find.text('Breitengrad'), findsNothing);
    expect(find.text('Längengrad'), findsNothing);

    // PLZ ändern und speichern → Geocoding läuft automatisch im Hintergrund.
    final plzField = find.widgetWithText(TextFormField, '04107');
    await tester.ensureVisible(plzField);
    await tester.enterText(plzField, '04109');
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Speichern'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Speichern'));
    await tester.pumpAndSettle();

    expect(adapter.called('GET', '/api/geocode'), isTrue);
    final patch = adapter.requests.lastWhere((r) => r.method == 'PATCH');
    final body = patch.data as Map<String, dynamic>;
    expect(body['address'], 'Karl-Tauchnitz-Straße 12, 04109 Leipzig');
    expect(body['latitude'], closeTo(52.521981, 0.0001));
    expect(body['longitude'], closeTo(13.413636, 0.0001));
  });

  testWidgets('isCurrentUserAdmin erkennt Admins', (tester) async {
    final adapter = _FakeAdapter({
      'POST /api/auth/login': {
        'data': {
          'id': 1,
          'email': 'admin@test.local',
          'role': 'admin',
          'authToken': 'token',
        },
      },
    });
    final auth = AuthProvider(AuthService(_client(adapter)));
    await tester.runAsync(() => auth.login(email: 'admin@test.local', password: 'x'));

    await tester.pumpWidget(
      ChangeNotifierProvider<AuthProvider>.value(
        value: auth,
        child: _host(
          Builder(
            builder: (context) =>
                Text(isCurrentUserAdmin(context) ? 'ADMIN' : 'USER'),
          ),
        ),
      ),
    );

    expect(find.text('ADMIN'), findsOneWidget);
  });

  testWidgets('confirmDelete liefert true nach Bestätigung', (tester) async {
    bool? result;
    await tester.pumpWidget(
      _host(
        Builder(
          builder: (context) => ElevatedButton(
            onPressed: () async {
              result = await confirmDelete(context, 'Testobjekt');
            },
            child: const Text('delete'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('delete'));
    await tester.pumpAndSettle();
    expect(find.text('Löschen bestätigen'), findsOneWidget);

    await tester.tap(find.text('Löschen'));
    await tester.pumpAndSettle();
    expect(result, isTrue);
    expect(find.text('Löschen bestätigen'), findsNothing);
  });
}
