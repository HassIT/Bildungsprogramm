import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bildungsprogramm_app/models/school_year.dart';
import 'package:bildungsprogramm_app/services/services.dart';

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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('SchoolYear', () {
    test('fromJson mit Sprache und Datum', () {
      final year = SchoolYear.fromJson({
        'id': 'sj1',
        'name': '2026/27',
        'sprache': 'en',
        'startDate': '2026-08-01',
        'endDate': '2027-07-31',
        'active': true,
        'itemCount': 5,
      });
      expect(year.id, 'sj1');
      expect(year.name, '2026/27');
      expect(year.sprache, 'en');
      expect(year.active, isTrue);
      expect(year.itemCount, 5);
      expect(year.dateRangeLabel, '01.08.2026 – 31.07.2027');
    });

    test('Default-Sprache ist Deutsch und leeres Datum ergibt leeres Label', () {
      final year = SchoolYear.fromJson({'id': 'sj2', 'name': 'Test'});
      expect(year.sprache, 'de');
      expect(year.active, isFalse);
      expect(year.dateRangeLabel, '');
    });

    test('dateRangeLabel zeigt Fragezeichen bei fehlendem Rand', () {
      final onlyStart = SchoolYear(
        id: '1',
        name: 'X',
        startDate: DateTime(2026, 8, 1),
      );
      expect(onlyStart.dateRangeLabel, '01.08.2026 – ?');
      final onlyEnd = SchoolYear(
        id: '1',
        name: 'X',
        endDate: DateTime(2027, 7, 31),
      );
      expect(onlyEnd.dateRangeLabel, '? – 31.07.2027');
    });
  });

  group('SchoolSubject', () {
    test('fromJson mit allen Feldern und Defaults', () {
      final subject = SchoolSubject.fromJson({
        'id': 10,
        'titel': 'Physik',
        'parentId': 1,
        'parentTitle': 'Wissenschaft',
        'beschreibung': 'Beschreibung',
      });
      expect(subject.id, 10);
      expect(subject.titel, 'Physik');
      expect(subject.parentId, 1);
      expect(subject.parentTitle, 'Wissenschaft');
      expect(subject.beschreibung, 'Beschreibung');

      final minimal = SchoolSubject.fromJson({'id': '2', 'titel': 'Mathe'});
      expect(minimal.id, 2);
      expect(minimal.parentId, isNull);
    });
  });

  group('SchoolYearItem', () {
    test('fromJson mit Sprache, Datei und Quiz', () {
      final item = SchoolYearItem.fromJson({
        'id': 'i1',
        'schoolYearId': 'sj1',
        'treeId': 10,
        'treeTitle': 'Physik',
        'contentType': 'test',
        'title': 'Quiz',
        'sprache': 'fr',
        'description': 'Desc',
        'filePath': 'a/b.pdf',
        'fileName': 'b.pdf',
        'mimeType': 'application/pdf',
        'fileSizeBytes': 2048,
        'videoUrl': 'https://example.org/v.mp4',
        'quizQuestionCount': 3,
      });
      expect(item.id, 'i1');
      expect(item.sprache, 'fr');
      expect(item.hasFile, isTrue);
      expect(item.hasQuiz, isTrue);
      expect(item.isTest, isTrue);
      expect(item.isVideo, isFalse);
      expect(item.formattedSize, '2 KB');
    });

    test('Flags und Größenformatierung', () {
      const video = SchoolYearItem(
        id: 'v',
        schoolYearId: 'sj',
        treeId: 1,
        contentType: 'video',
        title: 'Video',
        fileSizeBytes: 5 * 1024 * 1024,
      );
      expect(video.sprache, 'de');
      expect(video.isVideo, isTrue);
      expect(video.hasFile, isFalse);
      expect(video.hasQuiz, isFalse);
      expect(video.formattedSize, '5.0 MB');

      const small = SchoolYearItem(
        id: 's',
        schoolYearId: 'sj',
        treeId: 1,
        contentType: 'dokument',
        title: 'Klein',
        fileSizeBytes: 500,
      );
      expect(small.formattedSize, '500 B');

      const empty = SchoolYearItem(
        id: 'e',
        schoolYearId: 'sj',
        treeId: 1,
        contentType: 'dokument',
        title: 'Leer',
      );
      expect(empty.formattedSize, '');
    });
  });

  group('Schuljahr-Quiz-Modelle', () {
    test('SchoolQuizQuestion und Optionen parsen', () {
      final question = SchoolQuizQuestion.fromJson({
        'id': 1,
        'prompt': 'Frage?',
        'explanation': 'Weil.',
        'options': [
          {'id': 1, 'text': 'A', 'correct': true},
          {'id': 2, 'text': 'B', 'correct': false},
          {'id': 3, 'text': 'C'},
        ],
      });
      expect(question.options, hasLength(3));
      expect(question.options.first.correct, isTrue);
      expect(question.options[1].correct, isFalse);
      expect(question.options[2].correct, isNull);
      expect(question.explanation, 'Weil.');
    });

    test('SchoolQuizAttemptResult parst Auswertung', () {
      final result = SchoolQuizAttemptResult.fromJson({
        'itemId': 'i1',
        'title': 'Quiz',
        'total': 2,
        'correctCount': 1,
        'scorePercent': 50,
        'results': [
          {
            'questionId': 1,
            'prompt': 'Frage',
            'correct': true,
            'selectedOptionId': 2,
            'correctOptionId': 2,
          },
        ],
      });
      expect(result.total, 2);
      expect(result.correctCount, 1);
      expect(result.scorePercent, 50);
      expect(result.results, hasLength(1));
      expect(result.results.first.correct, isTrue);
      expect(result.results.first.correctOptionId, 2);
    });
  });

  group('SchoolYearService', () {
    test('fetchSchoolYears sendet Sprachfilter', () async {
      final adapter = _FakeAdapter({
        'GET /api/school-years': {
          'data': [
            {'id': 'sj1', 'name': '2026/27', 'sprache': 'pl'},
          ],
        },
      });
      final dio = Dio(BaseOptions(baseUrl: 'http://test.local'))
        ..httpClientAdapter = adapter;
      final years = await SchoolYearService(ApiClient(dio: dio))
          .fetchSchoolYears(sprache: 'pl');
      expect(years, hasLength(1));
      expect(years.first.sprache, 'pl');
      expect(adapter.requests.single.queryParameters, {'sprache': 'pl'});
    });

    test('fetchSchoolYears ohne Sprache sendet keine Query', () async {
      final adapter = _FakeAdapter({
        'GET /api/school-years': {'data': []},
      });
      final dio = Dio(BaseOptions(baseUrl: 'http://test.local'))
        ..httpClientAdapter = adapter;
      final years = await SchoolYearService(ApiClient(dio: dio)).fetchSchoolYears();
      expect(years, isEmpty);
      expect(adapter.requests.single.queryParameters, isEmpty);
    });

    test('createSchoolYear sendet Sprache und optionale Daten', () async {
      final adapter = _FakeAdapter({
        'POST /api/school-years': {
          'data': {'id': 'sj2', 'name': 'Neu', 'sprache': 'es'},
        },
      });
      final dio = Dio(BaseOptions(baseUrl: 'http://test.local'))
        ..httpClientAdapter = adapter;
      final year = await SchoolYearService(ApiClient(dio: dio)).createSchoolYear(
        name: 'Neu',
        sprache: 'es',
        startDate: '2026-08-01',
        endDate: '2027-07-31',
        active: true,
      );
      expect(year.sprache, 'es');
      expect(adapter.requests.single.data, {
        'name': 'Neu',
        'sprache': 'es',
        'startDate': '2026-08-01',
        'endDate': '2027-07-31',
        'active': true,
      });
    });

    test('fetchItems sendet Filter inkl. Sprache', () async {
      final adapter = _FakeAdapter({
        'GET /api/school-years/sj1/items': {
          'data': [
            {
              'id': 'i1',
              'schoolYearId': 'sj1',
              'treeId': 10,
              'contentType': 'video',
              'title': 'V',
              'sprache': 'en',
            },
          ],
        },
      });
      final dio = Dio(BaseOptions(baseUrl: 'http://test.local'))
        ..httpClientAdapter = adapter;
      final items = await SchoolYearService(ApiClient(dio: dio)).fetchItems(
        'sj1',
        treeId: 10,
        contentType: 'video',
        sprache: 'en',
      );
      expect(items, hasLength(1));
      expect(items.first.sprache, 'en');
      expect(adapter.requests.single.queryParameters, {
        'treeId': 10,
        'contentType': 'video',
        'sprache': 'en',
      });
    });

    test('mediaUrl baut URL und liefert null bei leerem Pfad', () {
      final dio = Dio(BaseOptions(baseUrl: 'http://test.local'))
        ..httpClientAdapter = _FakeAdapter({});
      final service = SchoolYearService(ApiClient(dio: dio));
      expect(service.mediaUrl('a/b.pdf'), 'http://test.local/api/media/a/b.pdf');
      expect(service.mediaUrl(null), isNull);
      expect(service.mediaUrl('  '), isNull);
    });

    test('fetchQuiz liefert Fragen aus Antwort', () async {
      final adapter = _FakeAdapter({
        'GET /api/school-years/sj1/items/i1/quiz': {
          'data': {
            'questions': [
              {'id': 1, 'prompt': 'Frage?'},
            ],
          },
        },
      });
      final dio = Dio(BaseOptions(baseUrl: 'http://test.local'))
        ..httpClientAdapter = adapter;
      final questions = await SchoolYearService(ApiClient(dio: dio))
          .fetchQuiz('sj1', 'i1');
      expect(questions, hasLength(1));
      expect(questions.first.prompt, 'Frage?');
    });

    test('attemptQuiz sendet Antworten als Liste', () async {
      final adapter = _FakeAdapter({
        'POST /api/school-years/sj1/items/i1/quiz/attempt': {
          'data': {
            'itemId': 'i1',
            'title': 'Quiz',
            'total': 1,
            'correctCount': 1,
            'scorePercent': 100,
          },
        },
      });
      final dio = Dio(BaseOptions(baseUrl: 'http://test.local'))
        ..httpClientAdapter = adapter;
      final result = await SchoolYearService(ApiClient(dio: dio))
          .attemptQuiz('sj1', 'i1', {1: 2});
      expect(result.scorePercent, 100);
      expect(adapter.requests.single.data, {
        'answers': [
          {'questionId': 1, 'optionId': 2},
        ],
      });
    });
  });
}
