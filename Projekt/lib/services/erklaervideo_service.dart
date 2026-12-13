import 'package:dio/dio.dart';

import '../models/models.dart';
import 'api_client.dart';

/// Anbindung an die Erklär-Video-API (Scheduler + fertige Videos).
class ErklaervideoService {
  ErklaervideoService(this._client);

  final ApiClient _client;

  /// Legt einen asynchronen Auftrag an (Prompt + Referenzdateien).
  Future<SchedulerTask> create({
    required String prompt,
    String? titel,
    int? dauerSekunden,
    List<PickedFile> images = const [],
    PickedFile? video,
  }) async {
    final imageFiles = [
      for (final image in images)
        MultipartFile.fromBytes(
          image.bytes,
          filename: image.name,
          contentType: DioMediaType.parse(image.mimeType),
        ),
    ];
    final videoFiles = <MultipartFile>[
      if (video != null)
        MultipartFile.fromBytes(
          video.bytes,
          filename: video.name,
          contentType: DioMediaType.parse(video.mimeType),
        ),
    ];

    final json = await _client.postMultipart(
      '/api/erklaervideo',
      fields: {
        'prompt': prompt.trim(),
        if (titel != null && titel.trim().isNotEmpty) 'titel': titel.trim(),
        if (dauerSekunden != null) 'dauerSekunden': '$dauerSekunden',
      },
      files: {
        if (imageFiles.isNotEmpty) 'images': imageFiles,
        if (videoFiles.isNotEmpty) 'video': videoFiles,
      },
    );
    return SchedulerTask.fromJson(json);
  }

  /// Aktueller Fortschritt eines Auftrags.
  Future<SchedulerTask> fetchTask(int id) async {
    final json = await _client.getObject('/api/scheduler/$id');
    return SchedulerTask.fromJson(json);
  }

  /// Alle fertigen Erklär-Videos (neueste zuerst).
  Future<List<Erklaervideo>> fetchVideos() async {
    final rows = await _client.getList('/api/erklaervideo', query: {'limit': 100});
    return rows
        .whereType<Map<String, dynamic>>()
        .map(Erklaervideo.fromJson)
        .toList(growable: false);
  }

  /// Öffentliche URL einer fertigen Videodatei.
  String videoUrl(Erklaervideo video) =>
      '${_client.baseUrl}/api/media/erklaervideo/${video.dateiname}';

  /// Öffentliche URL des Vorschaubilds (falls vorhanden).
  String? thumbnailUrl(Erklaervideo video) {
    final thumbnail = video.thumbnail;
    if (thumbnail == null || thumbnail.isEmpty) return null;
    return '${_client.baseUrl}/api/media/erklaervideo/$thumbnail';
  }
}
