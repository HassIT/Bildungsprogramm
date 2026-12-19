import 'package:flutter_test/flutter_test.dart';
import 'package:bildungsprogramm_app/models/json_utils.dart';

void main() {
  group('readString', () {
    test('gibt String-Wert zurück', () {
      expect(readString('hello'), 'hello');
      expect(readString(42), '42');
      expect(readString(3.14), '3.14');
    });

    test('gibt Fallback bei null', () {
      expect(readString(null), '');
      expect(readString(null, 'default'), 'default');
    });
  });

  group('readStringOrNull', () {
    test('gibt String zurück wenn vorhanden', () {
      expect(readStringOrNull('text'), 'text');
    });

    test('gibt null bei null/leer', () {
      expect(readStringOrNull(null), isNull);
      expect(readStringOrNull(''), isNull);
      expect(readStringOrNull('  '), isNull);
    });
  });

  group('readInt', () {
    test('parsst int-Werte', () {
      expect(readInt(42), 42);
      expect(readInt(0), 0);
      expect(readInt(-5), -5);
    });

    test('parsst numerische Strings', () {
      expect(readInt('42'), 42);
      expect(readInt(3.7), 3);
    });

    test('Fallback bei ungültigen Werten', () {
      expect(readInt(null), 0);
      expect(readInt(null, -1), -1);
      expect(readInt('abc'), 0);
      expect(readInt('abc', 99), 99);
    });
  });

  group('readIntOrNull', () {
    test('parsst int-Werte', () {
      expect(readIntOrNull(10), 10);
      expect(readIntOrNull(0), 0);
    });

    test('gibt null bei ungültigen Werten', () {
      expect(readIntOrNull(null), isNull);
      expect(readIntOrNull('abc'), isNull);
      expect(readIntOrNull(''), isNull);
    });
  });

  group('readDoubleOrNull', () {
    test('parsst double-Werte', () {
      expect(readDoubleOrNull(3.14), closeTo(3.14, 0.001));
      expect(readDoubleOrNull(0.0), 0.0);
    });

    test('parsst numerische Strings', () {
      expect(readDoubleOrNull('3.14'), closeTo(3.14, 0.001));
    });

    test('gibt null bei ungültigen Werten', () {
      expect(readDoubleOrNull(null), isNull);
      expect(readDoubleOrNull('abc'), isNull);
    });
  });

  group('readBool', () {
    test('parsst bool-Werte', () {
      expect(readBool(true), isTrue);
      expect(readBool(false), isFalse);
    });

    test('parsst numerische Werte', () {
      expect(readBool(1), isTrue);
      expect(readBool(0), isFalse);
    });

    test('parsst String-Werte', () {
      expect(readBool('true'), isTrue);
      expect(readBool('True'), isTrue);
      expect(readBool('TRUE'), isTrue);
      expect(readBool('1'), isTrue);
      expect(readBool('false'), isFalse);
    });

    test('Fallback bei ungültigen Werten', () {
      expect(readBool(null), isFalse);
      expect(readBool('xyz'), isFalse);
      expect(readBool('true', true), isTrue);
    });
  });

  group('readDate', () {
    test('parsst gültige Datums-Strings', () {
      final dt = readDate('2026-12-09T14:30:00');
      expect(dt, isNotNull);
      expect(dt!.year, 2026);
      expect(dt.month, 12);
      expect(dt.day, 9);
      expect(dt.hour, 14);
      expect(dt.minute, 30);
    });

    test('gibt null bei ungültigen Werten', () {
      expect(readDate(null), isNull);
      expect(readDate(''), isNull);
      expect(readDate('nicht-ein-datum'), isNull);
    });
  });

  group('asMap', () {
    test('gibt Map unverändert zurück', () {
      final input = <String, dynamic>{'key': 'value'};
      final result = asMap(input);
      expect(result, {'key': 'value'});
    });

    test('konvertiert nicht-String-Keys', () {
      final input = {1: 'a', 2: 'b'};
      final result = asMap(input);
      expect(result, {'1': 'a', '2': 'b'});
    });

    test('gibt leere Map bei null/ungültig', () {
      expect(asMap(null), const {});
    });
  });

  group('readStringList', () {
    test('liest JSON-Array, trimmt, kleinschreibt und entfernt Duplikate', () {
      expect(
        readStringList(['DE', ' en ', 'de', '', 'fr']),
        ['de', 'en', 'fr'],
      );
    });

    test('liest kommagetrennte Zeichenkette', () {
      expect(readStringList('en, DE , fr,en'), ['en', 'de', 'fr']);
    });

    test('liefert leere Liste bei null, leerem String oder ungültigem Wert', () {
      expect(readStringList(null), isEmpty);
      expect(readStringList(''), isEmpty);
      expect(readStringList(42), isEmpty);
    });

    test('konvertiert Nicht-String-Einträge', () {
      expect(readStringList([1, 2, 1]), ['1', '2']);
    });
  });

  group('asMapList', () {
    test('konvertiert List von Maps', () {
      final input = [
        <String, dynamic>{'a': 1},
        <String, dynamic>{'b': 2},
      ];
      final result = asMapList(input);
      expect(result, hasLength(2));
      expect(result[0], {'a': 1});
      expect(result[1], {'b': 2});
    });

    test('gibt leere Liste bei null/ungültig', () {
      expect(asMapList(null), const []);
      expect(asMapList('string'), const []);
    });
  });
}
