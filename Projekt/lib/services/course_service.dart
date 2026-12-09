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
}
