import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

  test('fetchRoots parst Wurzelknoten inkl. Sprachen', () async {
    final adapter = _FakeAdapter({
      'GET /api/tree': {
        'data': [
          {
            'id': 1,
            'titel': 'Wissenschaft',
            'sprache': 'de',
            'sprachen': 'de,en',
          },
        ],
      },
    });
    final dio = Dio(BaseOptions(baseUrl: 'http://test.local'))
      ..httpClientAdapter = adapter;
    final roots = await TreeService(ApiClient(dio: dio)).fetchRoots();
    expect(roots, hasLength(1));
    expect(roots.first.sprachen, ['de', 'en']);
  });

  test('fetchChildren sendet parentId', () async {
    final adapter = _FakeAdapter({
      'GET /api/tree': {
        'data': [
          {'id': 2, 'titel': 'Kind', 'parentId': 1},
        ],
      },
    });
    final dio = Dio(BaseOptions(baseUrl: 'http://test.local'))
      ..httpClientAdapter = adapter;
    final children = await TreeService(ApiClient(dio: dio)).fetchChildren(1);
    expect(children, hasLength(1));
    expect(children.first.parentId, 1);
    expect(adapter.requests.single.queryParameters, {'parentId': 1});
  });

  test('search sendet flat und getrimmte Suche', () async {
    final adapter = _FakeAdapter({
      'GET /api/tree': {
        'data': [
          {'id': 3, 'titel': 'Physik'},
        ],
      },
    });
    final dio = Dio(BaseOptions(baseUrl: 'http://test.local'))
      ..httpClientAdapter = adapter;
    final nodes = await TreeService(ApiClient(dio: dio)).search('  Quanten  ');
    expect(nodes, hasLength(1));
    expect(adapter.requests.single.queryParameters, {
      'flat': 'true',
      'q': 'Quanten',
    });
  });

  test('searchVideos durchsucht Videos mit Limit 200', () async {
    final adapter = _FakeAdapter({
      'GET /api/videos': {
        'data': [
          {
            'id': 4,
            'treeId': 1,
            'videoId': 'v1',
            'titel': 'Video',
            'sprache': 'en',
            'sprachen': 'en,de',
          },
        ],
      },
    });
    final dio = Dio(BaseOptions(baseUrl: 'http://test.local'))
      ..httpClientAdapter = adapter;
    final videos = await TreeService(ApiClient(dio: dio)).searchVideos(' Licht ');
    expect(videos, hasLength(1));
    expect(videos.first.sprachen, ['en', 'de']);
    expect(adapter.requests.single.queryParameters, {
      'q': 'Licht',
      'limit': 200,
    });
  });

  test('fetchNode parst Detailknoten', () async {
    final adapter = _FakeAdapter({
      'GET /api/tree/7': {
        'data': {
          'id': 7,
          'titel': 'Detail',
          'sprache': 'de',
          'sprachen': ['de', 'pl'],
        },
      },
    });
    final dio = Dio(BaseOptions(baseUrl: 'http://test.local'))
      ..httpClientAdapter = adapter;
    final node = await TreeService(ApiClient(dio: dio)).fetchNode(7);
    expect(node.id, 7);
    expect(node.sprachen, ['de', 'pl']);
  });

  test('setUnderstood sendet PATCH und liest Ergebnis', () async {
    final adapter = _FakeAdapter({
      'PATCH /api/tree/8/understood': {
        'data': {'understood': true},
      },
    });
    final dio = Dio(BaseOptions(baseUrl: 'http://test.local'))
      ..httpClientAdapter = adapter;
    final service = TreeService(ApiClient(dio: dio));
    expect(await service.setUnderstood(8, true), isTrue);
    final request = adapter.requests.single;
    expect(request.method, 'PATCH');
    expect(request.data, {'understood': true});
  });

  test('fetchVideo parst Video inkl. Sprachen', () async {
    final adapter = _FakeAdapter({
      'GET /api/videos/9': {
        'data': {
          'id': 9,
          'treeId': 1,
          'videoId': 'v9',
          'titel': 'Video 9',
          'sprache': 'fr',
          'sprachen': ['fr', 'de'],
        },
      },
    });
    final dio = Dio(BaseOptions(baseUrl: 'http://test.local'))
      ..httpClientAdapter = adapter;
    final video = await TreeService(ApiClient(dio: dio)).fetchVideo(9);
    expect(video.id, 9);
    expect(video.sprache, 'fr');
    expect(video.sprachen, ['fr', 'de']);
  });
}
