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

  group('YouTubeChannelService', () {
    test('fetchChannels parst Liste inkl. Import-Sprache', () async {
      final adapter = _FakeAdapter({
        'GET /api/youtube-channels': {
          'data': [
            {
              'id': 1,
              'kanalName': 'Kanal A',
              'kanalUrl': 'https://www.youtube.com/@a',
              'sprache': 'en',
              'status': 'done',
            },
          ],
        },
      });
      final dio = Dio(BaseOptions(baseUrl: 'http://test.local'))
        ..httpClientAdapter = adapter;
      final channels = await YouTubeChannelService(ApiClient(dio: dio)).fetchChannels();
      expect(channels, hasLength(1));
      expect(channels.first.sprache, 'en');
      expect(channels.first.isDone, isTrue);
    });

    test('importChannel sendet URL und Import-Sprache', () async {
      final adapter = _FakeAdapter({
        'POST /api/youtube-channels': {
          'data': {
            'id': 2,
            'kanalName': '@neu',
            'kanalUrl': 'https://www.youtube.com/@neu',
            'sprache': 'fr',
            'status': 'pending',
          },
        },
      });
      final dio = Dio(BaseOptions(baseUrl: 'http://test.local'))
        ..httpClientAdapter = adapter;
      final channel = await YouTubeChannelService(ApiClient(dio: dio))
          .importChannel(' https://www.youtube.com/@neu ', sprache: 'fr');
      expect(channel.id, 2);
      expect(channel.sprache, 'fr');
      final request = adapter.requests.single;
      expect(request.method, 'POST');
      expect(request.path, '/api/youtube-channels');
      expect(request.data, {
        'urlOrId': 'https://www.youtube.com/@neu',
        'sprache': 'fr',
      });
    });

    test('fetchChannelDetail parst Kanal und Videos', () async {
      final adapter = _FakeAdapter({
        'GET /api/youtube-channels/3': {
          'data': {
            'channel': {
              'id': 3,
              'kanalName': 'Kanal',
              'kanalUrl': 'u',
              'sprache': 'es',
            },
            'videos': [
              {
                'id': 10,
                'videoId': 'v1',
                'titel': 'Video',
                'url': 'u',
                'sprache': 'es',
                'sprachen': ['es', 'de'],
              },
            ],
          },
        },
      });
      final dio = Dio(BaseOptions(baseUrl: 'http://test.local'))
        ..httpClientAdapter = adapter;
      final detail = await YouTubeChannelService(ApiClient(dio: dio))
          .fetchChannelDetail(3);
      expect(detail.channel.id, 3);
      expect(detail.channel.sprache, 'es');
      expect(detail.videos, hasLength(1));
      expect(detail.videos.first.sprachen, ['es', 'de']);
    });

    test('fetchChannelStatus parst Fortschritt', () async {
      final adapter = _FakeAdapter({
        'GET /api/youtube-channels/4/status': {
          'data': {
            'id': 4,
            'status': 'importing',
            'fortschritt': 65,
            'nachricht': 'Läuft',
            'videoCount': 50,
          },
        },
      });
      final dio = Dio(BaseOptions(baseUrl: 'http://test.local'))
        ..httpClientAdapter = adapter;
      final status = await YouTubeChannelService(ApiClient(dio: dio))
          .fetchChannelStatus(4);
      expect(status.status, 'importing');
      expect(status.fortschritt, 65);
      expect(status.isInProgress, isTrue);
    });

    test('updateChannelLanguage sendet PATCH mit neuer Sprache', () async {
      final adapter = _FakeAdapter({
        'PATCH /api/youtube-channels/6': {
          'data': {
            'id': 6,
            'kanalName': 'Kanal Sechs',
            'kanalUrl': 'u6',
            'sprache': 'en',
            'canEdit': true,
            'canDelete': true,
          },
        },
      });
      final dio = Dio(BaseOptions(baseUrl: 'http://test.local'))
        ..httpClientAdapter = adapter;
      final channel = await YouTubeChannelService(ApiClient(dio: dio))
          .updateChannelLanguage(6, 'en');
      expect(channel.sprache, 'en');
      expect(channel.canEdit, isTrue);
      final request = adapter.requests.single;
      expect(request.method, 'PATCH');
      expect(request.path, '/api/youtube-channels/6');
      expect(request.data, {'sprache': 'en', 'updateVideos': true});
    });

    test('updateChannelLanguage kann Videos unverändert lassen', () async {
      final adapter = _FakeAdapter({
        'PATCH /api/youtube-channels/6': {
          'data': {
            'id': 6,
            'kanalName': 'Kanal Sechs',
            'kanalUrl': 'u6',
            'sprache': 'fr',
          },
        },
      });
      final dio = Dio(BaseOptions(baseUrl: 'http://test.local'))
        ..httpClientAdapter = adapter;
      await YouTubeChannelService(ApiClient(dio: dio))
          .updateChannelLanguage(6, 'fr', updateVideos: false);
      expect(adapter.requests.single.data,
          {'sprache': 'fr', 'updateVideos': false});
    });

    test('updateVideoLanguage sendet PATCH für ein einzelnes Video', () async {
      final adapter = _FakeAdapter({
        'PATCH /api/youtube-channels/6/videos/12': {
          'data': {
            'id': 12,
            'videoId': 'v12',
            'titel': 'Video 12',
            'url': 'u12',
            'sprache': 'pl',
            'sprachen': ['pl', 'en'],
          },
        },
      });
      final dio = Dio(BaseOptions(baseUrl: 'http://test.local'))
        ..httpClientAdapter = adapter;
      final video = await YouTubeChannelService(ApiClient(dio: dio))
          .updateVideoLanguage(6, 12, 'pl');
      expect(video.sprache, 'pl');
      expect(video.sprachen, ['pl', 'en']);
      final request = adapter.requests.single;
      expect(request.method, 'PATCH');
      expect(request.path, '/api/youtube-channels/6/videos/12');
      expect(request.data, {'sprache': 'pl'});
    });

    test('deleteChannel sendet DELETE auf die Kanal-Route', () async {
      final adapter = _FakeAdapter({
        'DELETE /api/youtube-channels/6': {
          'data': {'id': 6, 'deleted': true},
        },
      });
      final dio = Dio(BaseOptions(baseUrl: 'http://test.local'))
        ..httpClientAdapter = adapter;
      await YouTubeChannelService(ApiClient(dio: dio)).deleteChannel(6);
      final request = adapter.requests.single;
      expect(request.method, 'DELETE');
      expect(request.path, '/api/youtube-channels/6');
    });

    test('fetchChannelVideos sendet Pagination und parst Sprachen', () async {
      final adapter = _FakeAdapter({
        'GET /api/youtube-channels/5/videos': {
          'data': [
            {
              'id': 11,
              'videoId': 'v2',
              'titel': 'Video 2',
              'url': 'u2',
              'sprache': 'en',
              'sprachen': 'en,de',
            },
          ],
        },
      });
      final dio = Dio(BaseOptions(baseUrl: 'http://test.local'))
        ..httpClientAdapter = adapter;
      final videos = await YouTubeChannelService(ApiClient(dio: dio))
          .fetchChannelVideos(5, limit: 20, offset: 40);
      expect(videos, hasLength(1));
      expect(videos.first.sprachen, ['en', 'de']);
      final request = adapter.requests.single;
      expect(request.queryParameters, {'limit': 20, 'offset': 40});
    });
  });
}
