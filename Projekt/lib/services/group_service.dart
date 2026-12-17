import '../models/models.dart';
import 'api_client.dart';

/// Lerngruppen: eigene Gruppen und Mitglieder verwalten.
class GroupService {
  GroupService(this._client);

  final ApiClient _client;

  Future<List<LearningGroup>> fetchGroups() async {
    final rows = await _client.getList('/api/groups');
    return rows
        .whereType<Map<String, dynamic>>()
        .map(LearningGroup.fromJson)
        .toList(growable: false);
  }

  Future<LearningGroup> fetchGroup(String id) async {
    final json = await _client.getObject('/api/groups/$id');
    return LearningGroup.fromJson(json);
  }

  Future<LearningGroup> createGroup({
    required String name,
    String? description,
  }) async {
    final json = await _client.post('/api/groups', body: {
      'name': name,
      if (description != null && description.trim().isNotEmpty)
        'description': description.trim(),
    });
    return LearningGroup.fromJson(json);
  }

  Future<LearningGroup> updateGroup(
    String id, {
    String? name,
    String? description,
  }) async {
    final json = await _client.patch('/api/groups/$id', body: {
      if (name != null) 'name': name,
      if (description != null) 'description': description,
    });
    return LearningGroup.fromJson(json);
  }

  Future<void> deleteGroup(String id) => _client.delete('/api/groups/$id');

  Future<LearningGroup> addMember(
    String groupId, {
    String? code,
    String? email,
  }) async {
    final json = await _client.post('/api/groups/$groupId/members', body: {
      if (code != null && code.trim().isNotEmpty) 'code': code.trim(),
      if (email != null && email.trim().isNotEmpty) 'email': email.trim(),
    });
    return LearningGroup.fromJson(json);
  }

  Future<LearningGroup?> removeMember(String groupId, int userId) async {
    final json = await _client.deleteObject('/api/groups/$groupId/members/$userId');
    if (json.isEmpty) return null;
    if (json['data'] is Map<String, dynamic>) {
      return LearningGroup.fromJson(json['data'] as Map<String, dynamic>);
    }
    return null;
  }
}
