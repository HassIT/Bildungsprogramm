import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bildungsprogramm_app/models/models.dart';
import 'package:bildungsprogramm_app/services/locale_provider.dart';
import 'package:bildungsprogramm_app/services/services.dart';
import 'package:bildungsprogramm_app/widgets/widgets.dart';

Future<void> _pumpUntil(WidgetTester tester, bool Function() condition) async {
  for (var i = 0; i < 50 && !condition(); i++) {
    await tester.pump(const Duration(milliseconds: 10));
  }
}

Widget _host(Widget child, {LocaleProvider? locale, ContentLanguageProvider? content}) {
  final app = MaterialApp(home: Scaffold(body: child));
  if (locale != null && content != null) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<LocaleProvider>.value(value: locale),
        ChangeNotifierProvider<ContentLanguageProvider>.value(value: content),
      ],
      child: app,
    );
  }
  if (locale != null) {
    return ChangeNotifierProvider<LocaleProvider>.value(value: locale, child: app);
  }
  if (content != null) {
    return ChangeNotifierProvider<ContentLanguageProvider>.value(
      value: content,
      child: app,
    );
  }
  return app;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('StatusChip & InfoChip', () {
    testWidgets('StatusChip zeigt übersetzten Status und kompakte Variante', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Row(
              children: [
                StatusChip(status: 'geprueft'),
                StatusChip(status: 'aktiv', compact: true),
              ],
            ),
          ),
        ),
      );
      expect(find.text('Geprüft'), findsOneWidget);
      expect(find.text('Aktiv'), findsOneWidget);
      final texts = tester.widgetList<Text>(find.byType(Text)).toList();
      expect(texts.first.style?.fontSize, 12);
      expect(texts.last.style?.fontSize, 11);
    });

    testWidgets('InfoChip zeigt Icon und Text', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: InfoChip(icon: Icons.schedule, label: '45 Min.'),
          ),
        ),
      );
      expect(find.byIcon(Icons.schedule), findsOneWidget);
      expect(find.text('45 Min.'), findsOneWidget);
    });
  });

  group('SectionHeader', () {
    testWidgets('zeigt Titel, Untertitel und Aktion', (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SectionHeader(
              title: 'Kurse',
              subtitle: 'Aktuelle Angebote',
              action: TextButton(
                onPressed: () => tapped = true,
                child: const Text('Alle'),
              ),
            ),
          ),
        ),
      );
      expect(find.text('Kurse'), findsOneWidget);
      expect(find.text('Aktuelle Angebote'), findsOneWidget);
      await tester.tap(find.text('Alle'));
      expect(tapped, isTrue);
    });

    testWidgets('ohne Untertitel und Aktion', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: SectionHeader(title: 'Nur Titel')),
        ),
      );
      expect(find.text('Nur Titel'), findsOneWidget);
      expect(find.byType(TextButton), findsNothing);
    });
  });

  group('TreeNodeCard', () {
    const node = KnowledgeNode(
      id: 7,
      titel: 'Physik',
      status: 'geprueft',
      sprache: 'de',
      sprachen: ['de', 'en'],
      beschreibung: 'Mechanik und Optik',
      schwierigkeit: 'fortgeschritten',
      lernzeitMin: 90,
      childCount: 3,
      videoCount: 2,
      noteCount: 1,
    );

    testWidgets('zeigt Knoteninformationen und reagiert auf Tap', (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TreeNodeCard(node: node, onTap: () => tapped = true),
          ),
        ),
      );
      expect(find.text('7'), findsOneWidget);
      expect(find.text('Physik'), findsOneWidget);
      expect(find.text('Geprüft'), findsOneWidget);
      expect(find.text('Mechanik und Optik'), findsOneWidget);
      expect(find.text('Fortgeschritten'), findsOneWidget);
      expect(find.text('1 Std. 30 Min.'), findsOneWidget);
      expect(find.text('3 Themen'), findsOneWidget);
      expect(find.text('2 Videos'), findsOneWidget);
      expect(find.text('1 Notizen'), findsOneWidget);
      await tester.tap(find.text('Physik'));
      expect(tapped, isTrue);
    });

    testWidgets('blendet Beschreibung aus und zeigt keine leeren Chips', (tester) async {
      const minimal = KnowledgeNode(id: 1, titel: 'Leer');
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: TreeNodeCard(node: minimal, showDescription: false),
          ),
        ),
      );
      expect(find.text('Leer'), findsOneWidget);
      expect(find.byType(InfoChip), findsNothing);
      expect(find.text('Angelegt'), findsOneWidget);
    });
  });

  group('AsyncView / ErrorView / EmptyState', () {
    testWidgets('zeigt Ladezustand und danach Daten', (tester) async {
      final completer = Completer<String>();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AsyncView<String>(
              future: completer.future,
              builder: (context, data) => Text('Daten: $data'),
            ),
          ),
        ),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      completer.complete('ok');
      await tester.pump();
      expect(find.text('Daten: ok'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('zeigt eigenen Lade-Widget', (tester) async {
      final completer = Completer<String>();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AsyncView<String>(
              future: completer.future,
              loading: const Text('Lädt …'),
              builder: (context, data) => Text(data),
            ),
          ),
        ),
      );
      expect(find.text('Lädt …'), findsOneWidget);
      completer.complete('fertig');
      await tester.pump();
    });

    testWidgets('zeigt ApiException-Meldung und Retry', (tester) async {
      var retried = 0;
      final completer = Completer<String>();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AsyncView<String>(
              future: completer.future,
              onRetry: () => retried++,
              builder: (context, data) => Text(data),
            ),
          ),
        ),
      );
      completer.completeError(const ApiException('Server nicht erreichbar'));
      await tester.pump();
      expect(find.text('Verbindung fehlgeschlagen'), findsOneWidget);
      expect(find.text('Server nicht erreichbar'), findsOneWidget);
      await tester.tap(find.text('Erneut versuchen'));
      expect(retried, 1);
    });

    testWidgets('zeigt generischen Fehler ohne Retry-Button', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ErrorView(error: StateError('kaputt')),
          ),
        ),
      );
      expect(find.text('Die Daten konnten nicht geladen werden.'), findsOneWidget);
      expect(find.byType(FilledButton), findsNothing);
    });

    testWidgets('zeigt Leerzustand bei fehlenden Daten', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AsyncView<String?>(
              future: Future<String?>.value(null),
              builder: (context, data) => const Text('nie'),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('Keine Daten'), findsOneWidget);
      expect(find.text('Für diese Ansicht liegen noch keine Daten vor.'), findsOneWidget);
    });

    testWidgets('EmptyState zeigt optionale Aktion', (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: EmptyState(
              icon: Icons.inbox_outlined,
              title: 'Leer',
              message: 'Noch nichts da',
              action: TextButton(
                onPressed: () => tapped = true,
                child: const Text('Neu'),
              ),
            ),
          ),
        ),
      );
      expect(find.text('Leer'), findsOneWidget);
      expect(find.text('Noch nichts da'), findsOneWidget);
      await tester.tap(find.text('Neu'));
      expect(tapped, isTrue);
    });
  });

  group('LanguageFlag & Sprachselektoren', () {
    testWidgets('LanguageFlag zeigt Semantik-Label und malt alle Sprachen', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Wrap(
              children: [
                LanguageFlag(code: 'de'),
                LanguageFlag(code: 'en', width: 18),
                LanguageFlag(code: 'es'),
                LanguageFlag(code: 'pl'),
                LanguageFlag(code: 'fr'),
                LanguageFlag(code: 'xx'),
              ],
            ),
          ),
        ),
      );
      expect(find.bySemanticsLabel('Deutsch'), findsOneWidget);
      expect(find.bySemanticsLabel('Français'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('LanguageSelector kompakt wechselt UI-Sprache', (tester) async {
      final locale = LocaleProvider();
      await tester.pumpWidget(
        _host(const LanguageSelector(compact: true), locale: locale),
      );
      await _pumpUntil(tester, () => locale.loaded);
      await tester.pump();
      await tester.tap(find.byType(PopupMenuButton<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Français').last);
      await tester.pumpAndSettle();
      expect(locale.locale.languageCode, 'fr');
    });

    testWidgets('LanguageSelector Dropdown wechselt UI-Sprache', (tester) async {
      final locale = LocaleProvider();
      await tester.pumpWidget(_host(const LanguageSelector(), locale: locale));
      await _pumpUntil(tester, () => locale.loaded);
      await tester.pump();
      expect(find.text('App-Sprache'), findsOneWidget);
      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Polski').last);
      await tester.pumpAndSettle();
      expect(locale.locale.languageCode, 'pl');
    });

    testWidgets('ContentLanguageSelector kompakt wechselt Inhaltssprache', (tester) async {
      final content = ContentLanguageProvider();
      await tester.pumpWidget(
        _host(const ContentLanguageSelector(compact: true), content: content),
      );
      await _pumpUntil(tester, () => content.loaded);
      await tester.pump();
      await tester.tap(find.byType(PopupMenuButton<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Español').last);
      await tester.pumpAndSettle();
      expect(content.languageCode, 'es');
    });

    testWidgets('ContentLanguageSelector Dropdown wechselt Inhaltssprache', (tester) async {
      final content = ContentLanguageProvider();
      await tester.pumpWidget(
        _host(const ContentLanguageSelector(), content: content),
      );
      await _pumpUntil(tester, () => content.loaded);
      await tester.pump();
      expect(find.text('Sprache der Videos/Inhalte'), findsOneWidget);
      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('English').last);
      await tester.pumpAndSettle();
      expect(content.languageCode, 'en');
    });
  });

  group('AppShell', () {
    Future<void> pumpShell(
      WidgetTester tester, {
      required Size size,
      required String initialLocation,
    }) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final router = GoRouter(
        initialLocation: initialLocation,
        routes: [
          GoRoute(
            path: '/courses',
            builder: (context, state) => const AppShell(child: Text('courses-page')),
          ),
          GoRoute(
            path: '/tree',
            builder: (context, state) => const AppShell(child: Text('tree-page')),
          ),
          GoRoute(
            path: '/profile',
            builder: (context, state) => const AppShell(child: Text('profile-page')),
          ),
        ],
      );
      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();
    }

    testWidgets('NavigationRail auf breitem Bildschirm', (tester) async {
      await pumpShell(
        tester,
        size: const Size(1400, 1100),
        initialLocation: '/tree',
      );
      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
      final rail = tester.widget<NavigationRail>(find.byType(NavigationRail));
      expect(rail.selectedIndex, 4);
      expect(find.text('Wissen'), findsOneWidget);
      expect(find.text('tree-page'), findsOneWidget);
      await tester.tap(find.text('Profil'));
      await tester.pumpAndSettle();
      expect(find.text('profile-page'), findsOneWidget);
    });

    testWidgets('NavigationBar auf schmalem Bildschirm', (tester) async {
      await pumpShell(
        tester,
        size: const Size(850, 1100),
        initialLocation: '/courses',
      );
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);
      final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
      expect(bar.selectedIndex, 1);
      expect(find.text('courses-page'), findsOneWidget);
      await tester.tap(find.text('Profil'));
      await tester.pumpAndSettle();
      expect(find.text('profile-page'), findsOneWidget);
    });
  });
}
