import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bildungsprogramm_app/services/content_language_provider.dart';
import 'package:bildungsprogramm_app/services/locale_provider.dart';

Future<void> _waitUntilLoaded(bool Function() isLoaded) async {
  for (var i = 0; i < 50 && !isLoaded(); i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    Intl.defaultLocale = null;
  });

  group('ContentLanguageProvider', () {
    test('Standardsprache ist Deutsch', () async {
      final provider = ContentLanguageProvider();
      await _waitUntilLoaded(() => provider.loaded);
      expect(provider.languageCode, 'de');
      expect(provider.languageName, 'Deutsch');
      expect(ContentLanguageProvider.supportedCodes,
          ['de', 'en', 'es', 'pl', 'fr']);
    });

    test('lädt gespeicherte Sprache', () async {
      SharedPreferences.setMockInitialValues({'content_language': 'pl'});
      final provider = ContentLanguageProvider();
      await _waitUntilLoaded(() => provider.loaded);
      expect(provider.languageCode, 'pl');
      expect(provider.languageName, 'Polski');
    });

    test('ignoriert ungültige gespeicherte Sprache', () async {
      SharedPreferences.setMockInitialValues({'content_language': 'xx'});
      final provider = ContentLanguageProvider();
      await _waitUntilLoaded(() => provider.loaded);
      expect(provider.languageCode, 'de');
    });

    test('setLanguageCode speichert gültige Sprache und benachrichtigt', () async {
      final provider = ContentLanguageProvider();
      await _waitUntilLoaded(() => provider.loaded);
      var notified = 0;
      provider.addListener(() => notified++);

      await provider.setLanguageCode('fr');
      expect(provider.languageCode, 'fr');
      expect(provider.languageName, 'Français');
      expect(notified, 1);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('content_language'), 'fr');
    });

    test('setLanguageCode ignoriert ungültige und gleiche Sprache', () async {
      final provider = ContentLanguageProvider();
      await _waitUntilLoaded(() => provider.loaded);
      var notified = 0;
      provider.addListener(() => notified++);

      await provider.setLanguageCode('xx');
      await provider.setLanguageCode('de');
      expect(provider.languageCode, 'de');
      expect(notified, 0);
    });
  });

  group('LocaleProvider', () {
    test('Standard-Locale ist Deutsch und unterstützt fünf Sprachen', () async {
      final provider = LocaleProvider();
      await _waitUntilLoaded(() => provider.loaded);
      expect(provider.locale.languageCode, 'de');
      expect(
        LocaleProvider.supportedLocales.map((l) => l.languageCode).toList(),
        ['de', 'en', 'es', 'pl', 'fr'],
      );
      expect(LocaleProvider.languageNames['fr'], 'Français');
      expect(LocaleProvider.languageFlags['pl'], '🇵🇱');
    });

    test('lädt gespeicherte UI-Sprache', () async {
      SharedPreferences.setMockInitialValues({'app_locale': 'es'});
      final provider = LocaleProvider();
      await _waitUntilLoaded(() => provider.loaded);
      expect(provider.locale.languageCode, 'es');
      expect(Intl.defaultLocale, 'es_ES');
    });

    test('ignoriert ungültige gespeicherte UI-Sprache', () async {
      SharedPreferences.setMockInitialValues({'app_locale': 'xx'});
      final provider = LocaleProvider();
      await _waitUntilLoaded(() => provider.loaded);
      expect(provider.locale.languageCode, 'de');
    });

    test('setLocale wechselt Sprache, setzt Intl und speichert', () async {
      final provider = LocaleProvider();
      await _waitUntilLoaded(() => provider.loaded);
      var notified = 0;
      provider.addListener(() => notified++);

      await provider.setLocale(const Locale('fr'));
      expect(provider.locale.languageCode, 'fr');
      expect(Intl.defaultLocale, 'fr_FR');
      expect(notified, 1);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('app_locale'), 'fr');
    });

    test('setLocale ignoriert gleiche Sprache und fällt bei unbekannter auf Deutsch zurück', () async {
      final provider = LocaleProvider();
      await _waitUntilLoaded(() => provider.loaded);
      await provider.setLocale(const Locale('de'));
      expect(provider.locale.languageCode, 'de');

      await provider.setLocale(const Locale('en'));
      expect(provider.locale.languageCode, 'en');
      await provider.setLocale(const Locale('xx'));
      expect(provider.locale.languageCode, 'de');
    });
  });
}
