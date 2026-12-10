import '../models/models.dart';
import 'api_client.dart';

class PersonService {
  PersonService(this._client);

  final ApiClient _client;

  Future<List<Person>> fetchPersons({
    String? role,
    String? query,
    int limit = 100,
  }) async {
    final rows = await _client.getList('/api/persons', query: {
      if (role != null) 'role': role,
      if (query != null && query.trim().isNotEmpty) 'q': query.trim(),
      'limit': limit,
    });
    return rows
        .whereType<Map<String, dynamic>>()
        .map(Person.fromJson)
        .toList(growable: false);
  }

  Future<Person> fetchPerson(String id) async {
    final json = await _client.getObject('/api/persons/$id');
    return Person.fromJson(json);
  }

  /// Legt eine neue Person an (nur Admin).
  Future<Person> create(Map<String, dynamic> body) async {
    final json = await _client.post('/api/persons', body: body);
    return Person.fromJson(json);
  }

  /// Aktualisiert eine Person (nur Admin).
  Future<Person> update(String id, Map<String, dynamic> body) async {
    final json = await _client.patch('/api/persons/$id', body: body);
    return Person.fromJson(json);
  }

  /// Löscht eine Person (nur Admin, soft delete).
  Future<void> delete(String id) => _client.delete('/api/persons/$id');
}
