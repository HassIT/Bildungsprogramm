import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bildungsprogramm_app/services/auth_provider.dart';
import 'package:bildungsprogramm_app/services/auth_service.dart';
import 'package:bildungsprogramm_app/services/locale_provider.dart';
import 'package:bildungsprogramm_app/services/services.dart';
import 'package:bildungsprogramm_app/views/home_view.dart';
import 'package:bildungsprogramm_app/views/login_view.dart';
import 'package:bildungsprogramm_app/views/profile_view.dart';
import 'package:bildungsprogramm_app/views/tree_detail_view.dart';
import 'package:bildungsprogramm_app/views/tree_view.dart';
import 'package:bildungsprogramm_app/views/youtube_channel_detail_view.dart';
import 'package:bildungsprogramm_app/views/youtube_channel_view.dart';
import 'package:bildungsprogramm_app/widgets/language_selector.dart';

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter([Map<String, Object?>? responses, this.onRequest])
      : responses = responses ?? {};

  final Map<String, Object?> responses;
  final Object? Function(RequestOptions options)? onRequest;
  final List<RequestOptions> requests = [];

  static String _key(RequestOptions options) {
    final query = options.queryParameters;
    if (query.isEmpty) return '${options.method} ${options.path}';
    final entries = query.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    return '${options.method} ${options.path}?'
        '${entries.map((e) => '${e.key}=${e.value}').join('&')}';
  }

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final body = onRequest?.call(options) ??
        responses[_key(options)] ??
        responses['${options.method} ${options.path}'] ??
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

  RequestOptions request(String method, String path) =>
      requests.lastWhere((r) => r.method == method && r.path == path);

  @override
  void close({bool force = false}) {}
}

ApiClient _client(_FakeAdapter adapter) {
  final dio = Dio(BaseOptions(baseUrl: 'http://test.local'));
  dio.httpClientAdapter = adapter;
  return ApiClient(dio: dio);
}

Map<String, dynamic> _loginResponse(List<String> languages) => {
      'data': {
        'id': 1,
        'email': 'test@example.com',
        'firstName': 'Test',
        'lastName': 'Nutzer',
        'role': 'teilnehmer',
        'verstandeneSprachen': languages,
        'authToken': 'token-123',
      },
    };

Future<AuthProvider> _authWithLanguages(
  _FakeAdapter adapter,
  List<String> languages,
) async {
  adapter.responses['POST /api/auth/login'] = _loginResponse(languages);
  final auth = AuthProvider(AuthService(_client(adapter)));
  await auth.login(email: 'test@example.com', password: 'secret');
  return auth;
}

void _setSurface(WidgetTester tester, {Size size = const Size(1000, 1600)}) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initializeDateFormatting('de_DE');
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    Intl.defaultLocale = 'de_DE';
  });

  group('HomeView', () {
    testWidgets('zeigt Kennzahlen, Termine und Wurzelknoten in Profilsprachen', (tester) async {
      _setSurface(tester);
      final adapter = _FakeAdapter({
        'GET /api/stats': {
          'data': {
            'courses': 4,
            'upcomingEvents': 2,
            'treeNodes': 65,
            'videos': 1833,
          },
        },
        'GET /api/events': {
          'data': [
            {
              'id': 'e1',
              'title': 'Mathe-Workshop',
              'courseId': 'c1',
              'courseName': 'Mathematik',
              'startTime': '2026-12-20T18:00:00',
              'status': 'geplant',
              'maxParticipants': 20,
              'registeredCount': 5,
            },
          ],
        },
        'GET /api/tree': {
          'data': [
            {
              'id': 1,
              'titel': 'Wissenschaft',
              'sprache': 'de',
              'sprachen': ['de'],
            },
            {
              'id': 2,
              'titel': 'Science',
              'sprache': 'en',
              'sprachen': ['en'],
            },
            {
              'id': 3,
              'titel': 'Physique',
              'sprache': 'fr',
              'sprachen': ['fr', 'de'],
            },
          ],
        },
      });
      final client = _client(adapter);
      final auth = (await tester.runAsync(() => _authWithLanguages(adapter, ['de'])))!;

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthProvider>.value(value: auth),
            ChangeNotifierProvider<LocaleProvider>(create: (_) => LocaleProvider()),
            Provider<StatsService>.value(value: StatsService(client)),
            Provider<EventService>.value(value: EventService(client)),
            Provider<TreeService>.value(value: TreeService(client)),
          ],
          child: const MaterialApp(home: HomeView()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('4'), findsOneWidget);
      expect(find.text('65'), findsOneWidget);
      expect(find.text('1833'), findsOneWidget);
      expect(find.text('Mathe-Workshop'), findsOneWidget);
      expect(find.text('Wissenschaft'), findsOneWidget);
      expect(find.text('Physique'), findsOneWidget);
      expect(find.text('Science'), findsNothing);
      expect(find.byType(PopupMenuButton<String>), findsOneWidget);
    });
  });

  group('TreeView', () {
    testWidgets('filtert Wurzelknoten nach Profilsprachen', (tester) async {
      _setSurface(tester);
      final adapter = _FakeAdapter({
        'GET /api/tree': {
          'data': [
            {
              'id': 1,
              'titel': 'Wissenschaft',
              'sprache': 'de',
              'sprachen': ['de'],
            },
            {
              'id': 2,
              'titel': 'Science',
              'sprache': 'en',
              'sprachen': ['en'],
            },
          ],
        },
      });
      final client = _client(adapter);
      final auth = (await tester.runAsync(() => _authWithLanguages(adapter, ['de'])))!;

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthProvider>.value(value: auth),
            Provider<TreeService>.value(value: TreeService(client)),
          ],
          child: const MaterialApp(home: TreeView()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Wissenschaft'), findsOneWidget);
      expect(find.text('Science'), findsNothing);
      expect(find.text('Wähle einen Bereich und tauche Schritt für Schritt tiefer in das Thema ein.'),
          findsOneWidget);
    });

    testWidgets('zeigt Leermeldung, wenn alle Einträge herausgefiltert werden', (tester) async {
      _setSurface(tester);
      final adapter = _FakeAdapter({
        'GET /api/tree': {
          'data': [
            {
              'id': 2,
              'titel': 'Science',
              'sprache': 'en',
              'sprachen': ['en'],
            },
          ],
        },
      });
      final client = _client(adapter);
      final auth = (await tester.runAsync(() => _authWithLanguages(adapter, ['de'])))!;

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthProvider>.value(value: auth),
            Provider<TreeService>.value(value: TreeService(client)),
          ],
          child: const MaterialApp(home: TreeView()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Keine Einträge in deinen Sprachen'), findsOneWidget);
      expect(find.text('Science'), findsNothing);
    });

    testWidgets('Suche filtert Knoten und Videos inkl. Übersetzungssprachen', (tester) async {
      _setSurface(tester);
      final adapter = _FakeAdapter({
        'GET /api/tree': {
          'data': [
            {
              'id': 1,
              'titel': 'Wissenschaft',
              'sprache': 'de',
              'sprachen': ['de'],
            },
          ],
        },
        'GET /api/tree?flat=true&q=Quanten': {
          'data': [
            {
              'id': 10,
              'titel': 'Quantenphysik',
              'sprache': 'de',
              'sprachen': ['de'],
            },
            {
              'id': 11,
              'titel': 'Quantum Physics',
              'sprache': 'en',
              'sprachen': ['en'],
            },
          ],
        },
        'GET /api/videos?limit=200&q=Quanten': {
          'data': [
            {
              'id': 20,
              'treeId': 10,
              'videoId': 'v1',
              'titel': 'Quanten erklärt',
              'kanal': 'Kanal',
              'sprache': 'de',
              'sprachen': ['de'],
            },
            {
              'id': 21,
              'treeId': 10,
              'videoId': 'v2',
              'titel': 'Quantum explained',
              'kanal': 'Channel',
              'sprache': 'en',
              'sprachen': ['en', 'de'],
            },
            {
              'id': 22,
              'treeId': 10,
              'videoId': 'v3',
              'titel': 'Quantique',
              'kanal': 'Chaîne',
              'sprache': 'fr',
              'sprachen': ['fr'],
            },
          ],
        },
      });
      final client = _client(adapter);
      final auth = (await tester.runAsync(() => _authWithLanguages(adapter, ['de'])))!;

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthProvider>.value(value: auth),
            Provider<TreeService>.value(value: TreeService(client)),
          ],
          child: const MaterialApp(home: TreeView()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Quanten');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();

      expect(find.text('1 Wissensknoten · 2 Videos'), findsOneWidget);
      expect(find.text('Quantenphysik'), findsOneWidget);
      expect(find.text('Quantum Physics'), findsNothing);
      expect(find.text('Quanten erklärt'), findsOneWidget);
      expect(find.text('Quantum explained'), findsOneWidget);
      expect(find.text('Quantique'), findsNothing);
      expect(find.text('Videos (2)'), findsOneWidget);
    });
  });

  group('TreeDetailView', () {
    testWidgets('filtert Vorfahren, Kinder und Videos und speichert kapiert', (tester) async {
      _setSurface(tester);
      final adapter = _FakeAdapter({
        'GET /api/tree/10': {
          'data': {
            'id': 10,
            'titel': 'Physik',
            'sprache': 'de',
            'sprachen': ['de'],
            'beschreibung': 'Mechanik und Optik',
            'detailgrad': 2,
            'status': 'geprueft',
            'schwierigkeit': 'fortgeschritten',
            'lernzeitMin': 90,
            'viewCount': 4,
            'childCount': 3,
            'videoCount': 3,
            'noteCount': 1,
            'ancestors': [
              {'id': 1, 'titel': 'Wissenschaft', 'sprachen': ['de']},
              {'id': 2, 'titel': 'Science', 'sprachen': ['en']},
            ],
            'children': [
              {'id': 11, 'titel': 'Mechanik', 'sprache': 'de', 'sprachen': ['de']},
              {'id': 12, 'titel': 'Optics', 'sprache': 'en', 'sprachen': ['en']},
              {'id': 13, 'titel': 'Relativité', 'sprache': 'fr', 'sprachen': ['fr', 'de']},
            ],
            'videos': [
              {
                'id': 20,
                'treeId': 10,
                'videoId': 'v1',
                'titel': 'Physik-Video',
                'kanal': 'Kanal',
                'sprache': 'de',
                'sprachen': ['de'],
              },
              {
                'id': 21,
                'treeId': 10,
                'videoId': 'v2',
                'titel': 'Physics Video',
                'kanal': 'Channel',
                'sprache': 'en',
                'sprachen': ['en'],
              },
              {
                'id': 22,
                'treeId': 10,
                'videoId': 'v3',
                'titel': 'Vidéo physique',
                'kanal': 'Chaîne',
                'sprache': 'fr',
                'sprachen': ['fr', 'de'],
              },
            ],
            'notes': [
              {
                'noteId': 'n1',
                'treeId': 10,
                'autor': 'Erika',
                'notizText': 'Gute Merkhilfe',
                'kategorie': 'praxistipp',
              },
            ],
          },
        },
        'PATCH /api/tree/10/understood': {
          'data': {'understood': true},
        },
      });
      final client = _client(adapter);
      final auth = (await tester.runAsync(() => _authWithLanguages(adapter, ['de'])))!;

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthProvider>.value(value: auth),
            Provider<TreeService>.value(value: TreeService(client)),
          ],
          child: const MaterialApp(home: TreeDetailView(nodeId: 10)),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Physik'), findsWidgets);
      expect(find.text('Mechanik und Optik'), findsOneWidget);
      expect(find.text('Wissenschaft'), findsOneWidget);
      expect(find.text('Science'), findsNothing);
      expect(find.text('Mechanik'), findsOneWidget);
      expect(find.text('Optics'), findsNothing);
      expect(find.text('Relativité'), findsOneWidget);
      expect(find.text('Physik-Video'), findsOneWidget);
      expect(find.text('Physics Video'), findsNothing);
      expect(find.text('Vidéo physique'), findsOneWidget);
      expect(find.text('Gute Merkhilfe'), findsOneWidget);

      await tester.ensureVisible(find.text('Als kapiert markieren'));
      await tester.tap(find.text('Als kapiert markieren'));
      await tester.pumpAndSettle();

      final patch = adapter.request('PATCH', '/api/tree/10/understood');
      expect(patch.data, {'understood': true});
      expect(find.text('Kapiert'), findsOneWidget);
    });

    testWidgets('zeigt Leermeldung, wenn der Knoten nicht in Profilsprachen passt', (tester) async {
      _setSurface(tester);
      final adapter = _FakeAdapter({
        'GET /api/tree/5': {
          'data': {
            'id': 5,
            'titel': 'Science',
            'sprache': 'en',
            'sprachen': ['en'],
          },
        },
      });
      final client = _client(adapter);
      final auth = (await tester.runAsync(() => _authWithLanguages(adapter, ['de'])))!;

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthProvider>.value(value: auth),
            Provider<TreeService>.value(value: TreeService(client)),
          ],
          child: const MaterialApp(home: TreeDetailView(nodeId: 5)),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Keine Einträge in deinen Sprachen'), findsOneWidget);
      expect(find.text('Science'), findsNothing);
    });
  });

  group('YouTubeChannelView', () {
    testWidgets('zeigt laufende Kanäle trotz abweichender Profilsprache', (tester) async {
      _setSurface(tester);
      final adapter = _FakeAdapter({
        'GET /api/youtube-channels': {
          'data': [
            {
              'id': 1,
              'kanalName': 'Deutscher Kanal',
              'kanalUrl': 'u1',
              'sprache': 'de',
              'status': 'done',
              'videoCount': 3,
            },
            {
              'id': 2,
              'kanalName': 'English Done',
              'kanalUrl': 'u2',
              'sprache': 'en',
              'status': 'done',
              'videoCount': 5,
            },
            {
              'id': 3,
              'kanalName': 'English Pending',
              'kanalUrl': 'u3',
              'sprache': 'en',
              'status': 'pending',
              'fortschritt': 0,
            },
            {
              'id': 4,
              'kanalName': 'Französisch Import',
              'kanalUrl': 'u4',
              'sprache': 'fr',
              'status': 'importing',
              'fortschritt': 42,
              'nachricht': 'Videos werden geladen',
            },
          ],
        },
      });
      final client = _client(adapter);
      final auth = (await tester.runAsync(() => _authWithLanguages(adapter, ['de'])))!;

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthProvider>.value(value: auth),
            Provider<YouTubeChannelService>.value(
              value: YouTubeChannelService(client),
            ),
          ],
          child: const MaterialApp(home: YouTubeChannelView()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Deutscher Kanal'), findsOneWidget);
      expect(find.text('English Pending'), findsOneWidget);
      expect(find.text('Französisch Import'), findsOneWidget);
      expect(find.text('English Done'), findsNothing);
      expect(find.text('Importiert 42%'), findsOneWidget);
      expect(find.text('Videos werden geladen'), findsOneWidget);

      // Import-Sprache auf Englisch umstellen: nur englische Kanäle
      // (plus laufende Importe) werden angezeigt.
      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('English').last);
      await tester.pumpAndSettle();

      expect(find.text('English Done'), findsOneWidget);
      expect(find.text('Deutscher Kanal'), findsNothing);
      expect(find.text('English Pending'), findsOneWidget);
      expect(find.text('Französisch Import'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await tester.pump();
    });

    testWidgets('Import sendet gewählte Sprache und zeigt neuen Kanal sofort', (tester) async {
      _setSurface(tester);
      var imported = false;
      final newChannel = {
        'id': 7,
        'kanalName': 'Nouveau Kanal',
        'kanalUrl': 'https://www.youtube.com/@neu',
        'sprache': 'fr',
        'status': 'pending',
        'fortschritt': 0,
      };
      final adapter = _FakeAdapter({}, (options) {
        if (options.method == 'POST' && options.path == '/api/youtube-channels') {
          imported = true;
          return {'data': newChannel};
        }
        if (options.method == 'GET' && options.path == '/api/youtube-channels') {
          return {'data': imported ? [newChannel] : []};
        }
        return null;
      });
      final client = _client(adapter);
      final auth = (await tester.runAsync(() => _authWithLanguages(adapter, ['de'])))!;

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthProvider>.value(value: auth),
            Provider<YouTubeChannelService>.value(
              value: YouTubeChannelService(client),
            ),
          ],
          child: const MaterialApp(home: YouTubeChannelView()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Noch keine Kanäle importiert'), findsOneWidget);

      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Français').last);
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byType(TextField),
        'https://www.youtube.com/@neu',
      );
      await tester.tap(find.text('Import'));
      await tester.pumpAndSettle();

      final post = adapter.request('POST', '/api/youtube-channels');
      expect(post.data, {
        'urlOrId': 'https://www.youtube.com/@neu',
        'sprache': 'fr',
      });
      expect(find.text('Nouveau Kanal'), findsOneWidget);
      expect(find.text('Import wurde gestartet.'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await tester.pump();
    });
  });

  group('YouTubeChannelDetail', () {
    testWidgets('zeigt alle importierten Videos unabhängig von Profilsprachen', (tester) async {
      _setSurface(tester);
      final adapter = _FakeAdapter({
        'GET /api/youtube-channels/5': {
          'data': {
            'channel': {
              'id': 5,
              'kanalName': 'Kanal Fünf',
              'kanalUrl': 'u5',
              'sprache': 'en',
              'status': 'done',
              'videoCount': 3,
            },
            'videos': [
              {
                'id': 1,
                'videoId': 'v1',
                'titel': 'Englisch mit DE',
                'url': 'https://youtube.com/watch?v=v1',
                'sprache': 'en',
                'sprachen': ['en', 'de'],
                'analyseStatus': 'assigned',
                'assignedTreeId': 10,
                'assignedTreeTitel': 'Physik',
                'konfidenz': 0.9,
              },
              {
                'id': 2,
                'videoId': 'v2',
                'titel': 'Französisch',
                'url': 'https://youtube.com/watch?v=v2',
                'sprache': 'fr',
                'sprachen': ['fr', 'es'],
                'analyseStatus': 'assigned',
                'assignedTreeId': 11,
                'assignedTreeTitel': 'Chemie',
              },
              {
                'id': 3,
                'videoId': 'v3',
                'titel': 'Deutsch original',
                'url': 'https://youtube.com/watch?v=v3',
                'sprache': 'de',
                'sprachen': ['de'],
                'analyseStatus': 'review',
                'vorgeschlagenerTreeTitel': 'Biologie',
              },
            ],
          },
        },
      });
      final client = _client(adapter);
      final auth = (await tester.runAsync(() => _authWithLanguages(adapter, ['de'])))!;

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthProvider>.value(value: auth),
            Provider<YouTubeChannelService>.value(
              value: YouTubeChannelService(client),
            ),
          ],
          child: const MaterialApp(home: YouTubeChannelDetail(channelId: 5)),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Kanal Fünf'), findsWidgets);
      expect(find.text('3 Videos'), findsOneWidget);
      expect(find.text('2 im Wissensbaum'), findsOneWidget);
      expect(find.text('1 zur Prüfung'), findsOneWidget);
      expect(find.text('Fertig'), findsOneWidget);
      expect(find.text('Englisch mit DE'), findsOneWidget);
      expect(find.text('Deutsch original'), findsOneWidget);
      expect(find.text('Französisch'), findsOneWidget);
      expect(find.text('Physik · 90 %'), findsOneWidget);
      final flagCodes = tester
          .widgetList<LanguageFlag>(find.byType(LanguageFlag))
          .map((flag) => flag.code)
          .toList();
      expect(flagCodes, containsAll(['en', 'de', 'fr', 'es']));
    });
  });

  group('YouTubeChannelDetail Video-Sprache', () {
    testWidgets('ändert die Import-Sprache eines einzelnen Videos über die Flagge',
        (tester) async {
      _setSurface(tester);
      final adapter = _FakeAdapter({}, (options) {
        if (options.method == 'GET' && options.path == '/api/youtube-channels/5') {
          return {
            'data': {
              'channel': {
                'id': 5,
                'kanalName': 'Kanal Fünf',
                'kanalUrl': 'u5',
                'sprache': 'de',
                'status': 'done',
                'videoCount': 1,
                'canEdit': true,
                'canDelete': true,
              },
              'videos': [
                {
                  'id': 1,
                  'videoId': 'v1',
                  'titel': 'Video Eins',
                  'url': 'https://youtube.com/watch?v=v1',
                  'sprache': 'de',
                  'sprachen': ['de', 'en'],
                  'analyseStatus': 'assigned',
                  'assignedTreeId': 10,
                  'assignedTreeTitel': 'Physik',
                },
              ],
            },
          };
        }
        if (options.method == 'PATCH' &&
            options.path == '/api/youtube-channels/5/videos/1') {
          return {
            'data': {
              'id': 1,
              'videoId': 'v1',
              'titel': 'Video Eins',
              'url': 'https://youtube.com/watch?v=v1',
              'sprache': 'en',
              'sprachen': ['en'],
              'analyseStatus': 'assigned',
              'assignedTreeId': 10,
              'assignedTreeTitel': 'Physik',
            },
          };
        }
        return null;
      });
      final client = _client(adapter);
      final auth = (await tester.runAsync(() => _authWithLanguages(adapter, ['de', 'en'])))!;

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthProvider>.value(value: auth),
            Provider<YouTubeChannelService>.value(
              value: YouTubeChannelService(client),
            ),
          ],
          child: const MaterialApp(home: YouTubeChannelDetail(channelId: 5)),
        ),
      );
      await tester.pumpAndSettle();

      // Kanal-Flagge + Video-Flagge sind beide editierbar.
      expect(find.byTooltip('Import-Sprache ändern'), findsNWidgets(2));
      await tester.tap(find.byTooltip('Import-Sprache ändern').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byType(DropdownButtonFormField<String>).last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('English').last);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Speichern'));
      await tester.pumpAndSettle();

      final patch =
          adapter.request('PATCH', '/api/youtube-channels/5/videos/1');
      expect(patch.data, {'sprache': 'en'});
      expect(find.text('Import-Sprache geändert.'), findsOneWidget);
    });
  });

  group('ProfileView', () {
    testWidgets('verlangt mindestens eine verstandene Sprache und speichert Auswahl', (tester) async {
      _setSurface(tester);
      final adapter = _FakeAdapter({
        'GET /api/auth/me': _loginResponse(['de']),
        'GET /api/deputies': {
          'data': {
            'barcodeCode': 'BDP-1234-5678',
            'deputiesEnabled': true,
            'deputies': [],
            'represented': [],
            'bookings': {'events': [], 'courses': []},
          },
        },
        'GET /api/bookings': {'data': []},
        'PATCH /api/auth/profile': {
          'data': {
            'id': 1,
            'email': 'test@example.com',
            'firstName': 'Test',
            'lastName': 'Nutzer',
            'role': 'teilnehmer',
            'verstandeneSprachen': ['en'],
          },
        },
      });
      final client = _client(adapter);
      final auth = (await tester.runAsync(() => _authWithLanguages(adapter, ['de'])))!;
      final authService = AuthService(client);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthProvider>.value(value: auth),
            Provider<AuthService>.value(value: authService),
            Provider<EventService>.value(value: EventService(client)),
            Provider<BookingService>.value(value: BookingService(client)),
            Provider<DeputyService>.value(value: DeputyService(client)),
            ChangeNotifierProvider<LocaleProvider>(create: (_) => LocaleProvider()),
          ],
          child: const MaterialApp(home: ProfileView()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Mein Profil'), findsOneWidget);
      expect(find.text('Sprachen, die ich verstehe'), findsOneWidget);

      final germanChip = find.widgetWithText(FilterChip, 'Deutsch');
      expect(tester.widget<FilterChip>(germanChip).selected, isTrue);
      await tester.ensureVisible(germanChip);
      await tester.pumpAndSettle();
      await tester.tap(germanChip);
      await tester.pumpAndSettle();

      final saveButton = find.text('Profil speichern');
      await tester.ensureVisible(saveButton);
      await tester.pumpAndSettle();
      await tester.tap(saveButton);
      await tester.pumpAndSettle();

      expect(find.text('Bitte mindestens eine Sprache auswählen.'), findsOneWidget);
      expect(adapter.called('PATCH', '/api/auth/profile'), isFalse);

      final englishChip = find.widgetWithText(FilterChip, 'English');
      await tester.ensureVisible(englishChip);
      await tester.pumpAndSettle();
      await tester.tap(englishChip);
      await tester.pumpAndSettle();
      await tester.ensureVisible(saveButton);
      await tester.pumpAndSettle();
      await tester.tap(saveButton);
      await tester.pumpAndSettle();

      final patch = adapter.request('PATCH', '/api/auth/profile');
      expect((patch.data as Map)['verstandeneSprachen'], ['en']);
      expect(find.text('Profil gespeichert'), findsOneWidget);
    });
  });

  group('LoginView', () {
    testWidgets('validiert Eingaben und navigiert nach erfolgreicher Anmeldung', (tester) async {
      _setSurface(tester);
      SharedPreferences.setMockInitialValues({
        'device_default_address': 'Teststraße 1, 12345 Teststadt',
        'device_default_address_lat': 50.0,
        'device_default_address_lng': 8.0,
        'device_use_default_address': true,
      });
      final adapter = _FakeAdapter({
        'POST /api/auth/login': _loginResponse(['de']),
        'POST /api/auth/geolocation': {
          'data': {'ok': true},
        },
      });
      final client = _client(adapter);
      final auth = AuthProvider(AuthService(client));
      final locale = LocaleProvider();
      final router = GoRouter(
        initialLocation: '/login',
        routes: [
          GoRoute(path: '/login', builder: (context, state) => const LoginView()),
          GoRoute(
            path: '/',
            builder: (context, state) => const Scaffold(body: Text('home-page')),
          ),
        ],
      );

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthProvider>.value(value: auth),
            ChangeNotifierProvider<LocaleProvider>.value(value: locale),
          ],
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(ElevatedButton, 'Anmelden'));
      await tester.pumpAndSettle();
      expect(find.text('Bitte E-Mail eingeben'), findsOneWidget);
      expect(find.text('Bitte Passwort eingeben'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).at(0), 'test@example.com');
      await tester.enterText(find.byType(TextFormField).at(1), 'secret');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Anmelden'));
      await tester.pumpAndSettle();

      final post = adapter.request('POST', '/api/auth/login');
      expect(post.data, {
        'email': 'test@example.com',
        'password': 'secret',
      });
      expect(find.text('home-page'), findsOneWidget);
      expect(auth.user?.email, 'test@example.com');
    });
  });
  group('YouTubeChannelView löschen', () {
    Map<String, Object?> channelJson({
      required int id,
      required String name,
      required bool canDelete,
      bool? canEdit,
      String sprache = 'de',
      int videoCount = 1,
    }) => {
          'id': id,
          'kanalName': name,
          'kanalUrl': 'https://www.youtube.com/@$id',
          'sprache': sprache,
          'status': 'done',
          'videoCount': videoCount,
          'createdBy': canDelete ? 1 : 2,
          'canEdit': canEdit ?? canDelete,
          'canDelete': canDelete,
        };

    testWidgets('zeigt Löschen nur für berechtigte Kanäle und löscht nach Bestätigung',
        (tester) async {
      _setSurface(tester);
      final adapter = _FakeAdapter({}, (options) {
        if (options.method == 'GET' && options.path == '/api/youtube-channels') {
          return {
            'data': [
              channelJson(id: 1, name: 'Kanal Eins', canDelete: true),
              channelJson(id: 2, name: 'Kanal Zwei', canDelete: false),
            ],
          };
        }
        if (options.method == 'DELETE' && options.path == '/api/youtube-channels/1') {
          return {'data': {'id': 1, 'deleted': true}};
        }
        return null;
      });
      final client = _client(adapter);
      final auth = (await tester.runAsync(() => _authWithLanguages(adapter, ['de'])))!;

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthProvider>.value(value: auth),
            Provider<YouTubeChannelService>.value(
              value: YouTubeChannelService(client),
            ),
          ],
          child: const MaterialApp(home: YouTubeChannelView()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byTooltip('Kanal-Import löschen'), findsOneWidget);
      expect(find.byTooltip('Import-Sprache ändern'), findsOneWidget);
      expect(find.text('Kanal Eins'), findsOneWidget);
      expect(find.text('Kanal Zwei'), findsOneWidget);
      final deleteIcon = tester.widget<Icon>(
        find.descendant(
          of: find.byTooltip('Kanal-Import löschen'),
          matching: find.byType(Icon),
        ),
      );
      expect(deleteIcon.icon, Icons.close);

      await tester.tap(find.byTooltip('Kanal-Import löschen'));
      await tester.pumpAndSettle();
      expect(find.text('Löschen bestätigen'), findsOneWidget);
      expect(find.text('Soll „Kanal Eins“ wirklich gelöscht werden?'), findsOneWidget);

      await tester.tap(find.widgetWithText(FilledButton, 'Löschen'));
      await tester.pumpAndSettle();

      expect(adapter.called('DELETE', '/api/youtube-channels/1'), isTrue);
      expect(find.text('Kanal Eins'), findsNothing);
      expect(find.text('Kanal Zwei'), findsOneWidget);
      expect(find.text('Kanal-Import gelöscht.'), findsOneWidget);
    });

    testWidgets('Abbrechen im Dialog löscht nicht', (tester) async {
      _setSurface(tester);
      final adapter = _FakeAdapter({
        'GET /api/youtube-channels': {
          'data': [channelJson(id: 1, name: 'Kanal Eins', canDelete: true)],
        },
      });
      final client = _client(adapter);
      final auth = (await tester.runAsync(() => _authWithLanguages(adapter, ['de'])))!;

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthProvider>.value(value: auth),
            Provider<YouTubeChannelService>.value(
              value: YouTubeChannelService(client),
            ),
          ],
          child: const MaterialApp(home: YouTubeChannelView()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Kanal-Import löschen'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Abbrechen'));
      await tester.pumpAndSettle();

      expect(adapter.called('DELETE', '/api/youtube-channels/1'), isFalse);
      expect(find.text('Kanal Eins'), findsOneWidget);
    });

    testWidgets('ändert die Import-Sprache eines Kanals', (tester) async {
      _setSurface(tester);
      final adapter = _FakeAdapter({}, (options) {
        if (options.method == 'GET' && options.path == '/api/youtube-channels') {
          return {
            'data': [channelJson(id: 1, name: 'Kanal Eins', canDelete: true)],
          };
        }
        if (options.method == 'PATCH' && options.path == '/api/youtube-channels/1') {
          return {
            'data': channelJson(
              id: 1,
              name: 'Kanal Eins',
              canDelete: true,
              sprache: 'en',
            ),
          };
        }
        return null;
      });
      final client = _client(adapter);
      final auth = (await tester.runAsync(() => _authWithLanguages(adapter, ['de'])))!;

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthProvider>.value(value: auth),
            Provider<YouTubeChannelService>.value(
              value: YouTubeChannelService(client),
            ),
          ],
          child: const MaterialApp(home: YouTubeChannelView()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Import-Sprache ändern'));
      await tester.pumpAndSettle();
      expect(find.text('Import-Sprache ändern'), findsWidgets);
      await tester.tap(find.byType(DropdownButtonFormField<String>).last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('English').last);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Speichern'));
      await tester.pumpAndSettle();

      final patch = adapter.request('PATCH', '/api/youtube-channels/1');
      expect(patch.data, {'sprache': 'en', 'updateVideos': true});
      expect(find.text('Import-Sprache geändert.'), findsOneWidget);
    });

    testWidgets('fragt bei mehreren Videos nach und kann nur den Kanal ändern',
        (tester) async {
      _setSurface(tester);
      final adapter = _FakeAdapter({}, (options) {
        if (options.method == 'GET' && options.path == '/api/youtube-channels') {
          return {
            'data': [
              channelJson(
                id: 1,
                name: 'Kanal Eins',
                canDelete: true,
                videoCount: 100,
              ),
            ],
          };
        }
        if (options.method == 'PATCH' && options.path == '/api/youtube-channels/1') {
          return {
            'data': channelJson(
              id: 1,
              name: 'Kanal Eins',
              canDelete: true,
              sprache: 'en',
              videoCount: 100,
            ),
          };
        }
        return null;
      });
      final client = _client(adapter);
      final auth = (await tester.runAsync(() => _authWithLanguages(adapter, ['de'])))!;

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthProvider>.value(value: auth),
            Provider<YouTubeChannelService>.value(
              value: YouTubeChannelService(client),
            ),
          ],
          child: const MaterialApp(home: YouTubeChannelView()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Import-Sprache ändern'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(DropdownButtonFormField<String>).last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('English').last);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Speichern'));
      await tester.pumpAndSettle();

      expect(find.text('Zugeordnete Beiträge ändern?'), findsOneWidget);
      expect(
        find.text(
          'Sollen auch alle 100 zugeordneten Beiträge auf English gesetzt werden?',
        ),
        findsOneWidget,
      );
      await tester.tap(find.widgetWithText(TextButton, 'Nur Kanal'));
      await tester.pumpAndSettle();

      final patch = adapter.request('PATCH', '/api/youtube-channels/1');
      expect(patch.data, {'sprache': 'en', 'updateVideos': false});
      expect(find.text('Import-Sprache geändert.'), findsOneWidget);
    });

    testWidgets('kann alle zugeordneten Beiträge mitändern oder abbrechen',
        (tester) async {
      _setSurface(tester);
      final adapter = _FakeAdapter({}, (options) {
        if (options.method == 'GET' && options.path == '/api/youtube-channels') {
          return {
            'data': [
              channelJson(
                id: 1,
                name: 'Kanal Eins',
                canDelete: true,
                videoCount: 100,
              ),
            ],
          };
        }
        if (options.method == 'PATCH' && options.path == '/api/youtube-channels/1') {
          return {
            'data': channelJson(
              id: 1,
              name: 'Kanal Eins',
              canDelete: true,
              sprache: 'en',
              videoCount: 100,
            ),
          };
        }
        return null;
      });
      final client = _client(adapter);
      final auth = (await tester.runAsync(() => _authWithLanguages(adapter, ['de'])))!;

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthProvider>.value(value: auth),
            Provider<YouTubeChannelService>.value(
              value: YouTubeChannelService(client),
            ),
          ],
          child: const MaterialApp(home: YouTubeChannelView()),
        ),
      );
      await tester.pumpAndSettle();

      Future<void> openDialogAndChoose(String label) async {
        await tester.tap(find.byTooltip('Import-Sprache ändern'));
        await tester.pumpAndSettle();
        await tester.tap(find.byType(DropdownButtonFormField<String>).last);
        await tester.pumpAndSettle();
        await tester.tap(find.text('English').last);
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(FilledButton, 'Speichern'));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(
          label == 'Abbrechen' ? TextButton : FilledButton,
          label,
        ));
        await tester.pumpAndSettle();
      }

      // Abbrechen ändert nichts.
      await openDialogAndChoose('Abbrechen');
      expect(adapter.called('PATCH', '/api/youtube-channels/1'), isFalse);
      expect(find.text('Kanal Eins'), findsOneWidget);

      // Alle Beiträge mitändern.
      await openDialogAndChoose('Alle Beiträge');
      final patch = adapter.request('PATCH', '/api/youtube-channels/1');
      expect(patch.data, {'sprache': 'en', 'updateVideos': true});
      expect(find.text('Import-Sprache geändert.'), findsOneWidget);
    });
  });

  group('YouTubeChannelDetail löschen', () {
    testWidgets('blendet Löschen ohne Berechtigung aus', (tester) async {
      _setSurface(tester);
      final adapter = _FakeAdapter({
        'GET /api/youtube-channels/5': {
          'data': {
            'channel': {
              'id': 5,
              'kanalName': 'Kanal Fünf',
              'kanalUrl': 'u5',
              'sprache': 'de',
              'status': 'done',
              'videoCount': 0,
              'canDelete': false,
            },
            'videos': [],
          },
        },
      });
      final client = _client(adapter);
      final auth = (await tester.runAsync(() => _authWithLanguages(adapter, ['de'])))!;

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthProvider>.value(value: auth),
            Provider<YouTubeChannelService>.value(
              value: YouTubeChannelService(client),
            ),
          ],
          child: const MaterialApp(home: YouTubeChannelDetail(channelId: 5)),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byTooltip('Kanal-Import löschen'), findsNothing);
    });

    testWidgets('löscht berechtigten Kanal und kehrt zur vorherigen Seite zurück',
        (tester) async {
      _setSurface(tester);
      final adapter = _FakeAdapter({}, (options) {
        if (options.method == 'GET' && options.path == '/api/youtube-channels/5') {
          return {
            'data': {
              'channel': {
                'id': 5,
                'kanalName': 'Kanal Fünf',
                'kanalUrl': 'u5',
                'sprache': 'de',
                'status': 'done',
                'videoCount': 0,
                'canDelete': true,
              },
              'videos': [],
            },
          };
        }
        if (options.method == 'DELETE' && options.path == '/api/youtube-channels/5') {
          return {'data': {'id': 5, 'deleted': true}};
        }
        return null;
      });
      final client = _client(adapter);
      final auth = (await tester.runAsync(() => _authWithLanguages(adapter, ['de'])))!;

      final router = GoRouter(
        initialLocation: '/',
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () => context.push('/youtube-channel/5'),
                  child: const Text('Kanal öffnen'),
                ),
              ),
            ),
          ),
          GoRoute(
            path: '/youtube-channel/:id',
            builder: (context, state) => YouTubeChannelDetail(
              channelId: int.parse(state.pathParameters['id']!),
            ),
          ),
        ],
      );
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthProvider>.value(value: auth),
            Provider<YouTubeChannelService>.value(
              value: YouTubeChannelService(client),
            ),
          ],
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kanal öffnen'));
      await tester.pumpAndSettle();

      expect(find.byTooltip('Kanal-Import löschen'), findsOneWidget);
      await tester.tap(find.byTooltip('Kanal-Import löschen'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Löschen'));
      await tester.pumpAndSettle();

      expect(adapter.called('DELETE', '/api/youtube-channels/5'), isTrue);
      expect(find.text('Kanal öffnen'), findsOneWidget);
      expect(find.text('Kanal-Import gelöscht.'), findsOneWidget);
    });
  });
}
