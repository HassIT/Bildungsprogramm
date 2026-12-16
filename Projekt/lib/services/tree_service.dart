import '../models/models.dart';
import 'api_client.dart';

class TreeService {
  TreeService(this._client);

  final ApiClient _client;

  Future<List<KnowledgeNode>> fetchRoots() async {
    final rows = await _client.getList('/api/tree');
    return _toNodes(rows);
  }

  Future<List<KnowledgeNode>> fetchChildren(int parentId) async {
    final rows = await _client.getList('/api/tree', query: {'parentId': parentId});
    return _toNodes(rows);
  }

  Future<List<KnowledgeNode>> search(String query) async {
    final rows = await _client.getList('/api/tree', query: {
      'flat': 'true',
      'q': query.trim(),
    });
    return _toNodes(rows);
  }

  /// Durchsucht die verknüpften Videos (Titel und Beschreibung).
  Future<List<YoutubeVideo>> searchVideos(String query) async {
    final rows = await _client.getList('/api/videos', query: {
      'q': query.trim(),
      'limit': 200,
    });
    return rows
        .whereType<Map<String, dynamic>>()
        .map(YoutubeVideo.fromJson)
        .toList(growable: false);
  }

  Future<KnowledgeNode> fetchNode(int id) async {
    final json = await _client.getObject('/api/tree/$id');
    return KnowledgeNode.fromJson(json);
  }

  /// Markiert einen Wissensknoten als „kapiert“ bzw. entfernt die Markierung.
  Future<bool> setUnderstood(int id, bool understood) async {
    final json = await _client.patch(
      '/api/tree/$id/understood',
      body: {'understood': understood},
    );
    return json['understood'] == true;
  }

  /// Lädt ein Video inklusive Beschreibung und Transkript aus der API.
  Future<YoutubeVideo> fetchVideo(int id) async {
    final json = await _client.getObject('/api/videos/$id');
    return YoutubeVideo.fromJson(json);
  }

  List<KnowledgeNode> _toNodes(List<dynamic> rows) {
    return rows
        .whereType<Map<String, dynamic>>()
        .map(KnowledgeNode.fromJson)
        .toList(growable: false);
  }
}
