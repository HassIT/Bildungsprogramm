import 'dart:async';

import '../models/models.dart';
import '../models/json_utils.dart';
import 'api_client.dart';

/// Service für YouTube-Kanal-Import und -Analyse.
class YouTubeChannelService {
  YouTubeChannelService(this._client);

  final ApiClient _client;

  /// Liste aller importierten Kanäle.
  Future<List<YouTubeChannel>> fetchChannels() async {
    final rows = await _client.getList('/api/youtube-channels');
    return rows
        .whereType<Map<String, dynamic>>()
        .map(YouTubeChannel.fromJson)
        .toList(growable: false);
  }

  /// Importiert oder startet einen Kanal-Import.
  Future<YouTubeChannel> importChannel(
    String urlOrId, {
    String sprache = 'de',
  }) async {
    final json = await _client.post('/api/youtube-channels', body: {
      'urlOrId': urlOrId.trim(),
      'sprache': sprache,
    });
    return YouTubeChannel.fromJson(json);
  }

  /// Ändert die Import-Sprache eines Kanals.
  Future<YouTubeChannel> updateChannelLanguage(
    int channelId,
    String sprache, {
    bool updateVideos = true,
  }) async {
    final json = await _client.patch(
      '/api/youtube-channels/$channelId',
      body: {'sprache': sprache, 'updateVideos': updateVideos},
    );
    return YouTubeChannel.fromJson(json);
  }

  /// Ändert die Import-Sprache eines einzelnen Kanal-Videos.
  Future<YouTubeChannelVideo> updateVideoLanguage(
    int channelId,
    int videoId,
    String sprache,
  ) async {
    final json = await _client.patch(
      '/api/youtube-channels/$channelId/videos/$videoId',
      body: {'sprache': sprache},
    );
    return YouTubeChannelVideo.fromJson(json);
  }

  /// Löscht einen Kanal-Import inklusive Videos und Wissensbaum-Zuordnungen.
  Future<void> deleteChannel(int channelId) async {
    await _client.delete('/api/youtube-channels/$channelId');
  }

  /// Holt die Details eines Kanals inklusive seiner Videos.
  Future<YouTubeChannelDetailData> fetchChannelDetail(int channelId) async {
    final json = await _client.getObject('/api/youtube-channels/$channelId');
    return YouTubeChannelDetailData.fromJson(json);
  }

  /// Pollt den Import-Status eines Kanals.
  Future<ChannelImportStatus> fetchChannelStatus(int channelId) async {
    final json = await _client.getObject('/api/youtube-channels/$channelId/status');
    return ChannelImportStatus.fromJson(json);
  }

  /// Videos eines Kanals laden.
  Future<List<YouTubeChannelVideo>> fetchChannelVideos(int channelId,
      {int limit = 100, int offset = 0}) async {
    final rows = await _client.getList('/api/youtube-channels/$channelId/videos', query: {
      'limit': limit,
      'offset': offset,
    });
    return rows
        .whereType<Map<String, dynamic>>()
        .map(YouTubeChannelVideo.fromJson)
        .toList(growable: false);
  }

  /// Startet einen Polling-Stream für den Kanal-Import-Status.
  Stream<ChannelImportStatus> watchChannelStatus(int channelId) {
    return Stream.periodic(const Duration(seconds: 3)).asyncExpand((_) async* {
      try {
        final status = await fetchChannelStatus(channelId);
        yield status;
        if (!status.isInProgress) return; // Stop when done/failed
      } catch (_) {
        // Ignore polling errors
      }
    });
  }
}

/// Kanaldetails inklusive Videos.
class YouTubeChannelDetailData {
  const YouTubeChannelDetailData({
    required this.channel,
    this.videos = const [],
  });

  final YouTubeChannel channel;
  final List<YouTubeChannelVideo> videos;

  factory YouTubeChannelDetailData.fromJson(Map<String, dynamic> json) {
    final raw = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;
    return YouTubeChannelDetailData(
      channel: YouTubeChannel.fromJson(
        raw['channel'] is Map<String, dynamic>
            ? raw['channel'] as Map<String, dynamic>
            : raw,
      ),
      videos: asMapList(raw['videos'])
          .map(YouTubeChannelVideo.fromJson)
          .toList(growable: false),
    );
  }
}
