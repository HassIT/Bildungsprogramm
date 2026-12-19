import 'package:flutter_test/flutter_test.dart';
import 'package:bildungsprogramm_app/utils/video_language.dart';

void main() {
  group('videoMatchesLanguage', () {
    test('erkennt exakte Sprachcodes', () {
      expect(videoMatchesLanguage('de', 'de'), isTrue);
      expect(videoMatchesLanguage('en', 'en'), isTrue);
      expect(videoMatchesLanguage('de', 'en'), isFalse);
    });

    test('akzeptiert Regions- und Länderangaben', () {
      expect(videoMatchesLanguage('de-DE', 'de'), isTrue);
      expect(videoMatchesLanguage('de_AT', 'de'), isTrue);
      expect(videoMatchesLanguage('es-419', 'es'), isTrue);
      expect(videoMatchesLanguage('fr-CA', 'fr'), isTrue);
      expect(videoMatchesLanguage('pt-BR', 'es'), isFalse);
    });

    test('erkennt ausgeschriebene Sprachnamen', () {
      expect(videoMatchesLanguage('Deutsch', 'de'), isTrue);
      expect(videoMatchesLanguage('English', 'en'), isTrue);
      expect(videoMatchesLanguage('español', 'es'), isTrue);
      expect(videoMatchesLanguage('Polski', 'pl'), isTrue);
      expect(videoMatchesLanguage('Français', 'fr'), isTrue);
    });

    test('leerer Zielcode passt immer, leere Video-Sprache nie', () {
      expect(videoMatchesLanguage('', ''), isTrue);
      expect(videoMatchesLanguage('de', ''), isTrue);
      expect(videoMatchesLanguage('', 'de'), isFalse);
      expect(videoMatchesLanguage('   ', 'de'), isFalse);
    });

    test('Groß-/Kleinschreibung wird ignoriert', () {
      expect(videoMatchesLanguage('EN', 'En'), isTrue);
      expect(videoMatchesLanguage('De-de', 'DE'), isTrue);
    });
  });

  group('contentMatchesAnyLanguage', () {
    test('passt bei mindestens einer Profilsprache', () {
      expect(contentMatchesAnyLanguage('en', ['de', 'en']), isTrue);
      expect(contentMatchesAnyLanguage('fr', ['de', 'en']), isFalse);
    });

    test('leere Liste fällt auf Deutsch zurück', () {
      expect(contentMatchesAnyLanguage('de', const []), isTrue);
      expect(contentMatchesAnyLanguage('de-DE', const []), isTrue);
      expect(contentMatchesAnyLanguage('en', const []), isFalse);
    });

    test('ignoriert leere und leerraumbehaftete Codes', () {
      expect(contentMatchesAnyLanguage('es', [' ', '', ' ES ']), isTrue);
      expect(contentMatchesAnyLanguage('de', ['', '  ']), isTrue);
    });
  });

  group('videoMatchesLanguageList', () {
    test('Original- oder Übersetzungssprache passt', () {
      expect(videoMatchesLanguageList('en', ['en', 'de'], 'en'), isTrue);
      expect(videoMatchesLanguageList('en', ['en', 'de'], 'de'), isTrue);
      expect(videoMatchesLanguageList('en', ['en', 'de'], 'pl'), isFalse);
    });

    test('leere Übersetzungsliste nutzt nur die Original-Sprache', () {
      expect(videoMatchesLanguageList('fr', const [], 'fr'), isTrue);
      expect(videoMatchesLanguageList('fr', const [], 'de'), isFalse);
    });
  });

  group('contentMatchesAnyLanguageList', () {
    test('Profilsprache kann über Übersetzungssprache passen', () {
      expect(
        contentMatchesAnyLanguageList('en', ['en', 'de', 'fr'], ['fr', 'pl']),
        isTrue,
      );
      expect(
        contentMatchesAnyLanguageList('en', ['en', 'de'], ['pl', 'es']),
        isFalse,
      );
    });

    test('leere Profilsprachen fallen auf Deutsch zurück', () {
      expect(
        contentMatchesAnyLanguageList('en', ['en', 'de'], const []),
        isTrue,
      );
      expect(
        contentMatchesAnyLanguageList('en', ['en', 'fr'], const []),
        isFalse,
      );
    });

    test('ignoriert leere Profilsprachen', () {
      expect(
        contentMatchesAnyLanguageList('de', ['de'], ['', '  ']),
        isTrue,
      );
    });
  });
}
