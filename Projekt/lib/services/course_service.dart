import '../models/models.dart';
import 'api_client.dart';

class CourseService {
  CourseService(this._client);

  final ApiClient _client;

  Future<List<Course>> fetchCourses({
    String? query,
    String? status,
    String? category,
    int limit = 100,
  }) async {
    final rows = await _client.getList('/api/courses', query: {
      if (query != null && query.trim().isNotEmpty) 'q': query.trim(),
      if (status != null) 'status': status,
      if (category != null) 'category': category,
      'limit': limit,
    });
    return rows
        .whereType<Map<String, dynamic>>()
        .map(Course.fromJson)
        .toList(growable: false);
  }

  Future<Course> fetchCourse(String id) async {
    final json = await _client.getObject('/api/courses/$id');
    return Course.fromJson(json);
  }

  /// Lädt ein Material inklusive standardisiertem Inhalt aus der API.
  Future<LearningMaterial> fetchMaterial(String id) async {
    final json = await _client.getObject('/api/materials/$id');
    return LearningMaterial.fromJson(json);
  }

  /// Legt einen neuen Kurs an (nur Admin).
  Future<Course> create(Map<String, dynamic> body) async {
    final json = await _client.post('/api/courses', body: body);
    return Course.fromJson(json);
  }

  /// Aktualisiert einen Kurs (nur Admin).
  Future<Course> update(String id, Map<String, dynamic> body) async {
    final json = await _client.patch('/api/courses/$id', body: body);
    return Course.fromJson(json);
  }

  /// Löscht einen Kurs (nur Admin, soft delete).
  Future<void> delete(String id) => _client.delete('/api/courses/$id');
}
