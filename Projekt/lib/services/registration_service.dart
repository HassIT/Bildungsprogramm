import '../models/models.dart';
import 'api_client.dart';

class RegistrationService {
  RegistrationService(this._client);

  final ApiClient _client;

  Future<List<Registration>> fetchRegistrations({
    String? eventId,
    String? personId,
    String? status,
  }) async {
    final rows = await _client.getList('/api/registrations', query: {
      if (eventId != null) 'eventId': eventId,
      if (personId != null) 'personId': personId,
      if (status != null) 'status': status,
      'limit': 100,
    });
    return rows
        .whereType<Map<String, dynamic>>()
        .map(Registration.fromJson)
        .toList(growable: false);
  }

  Future<Registration> create({
    required String personId,
    required String eventId,
    String? notes,
  }) async {
    final json = await _client.post('/api/registrations', body: {
      'personId': personId,
      'eventId': eventId,
      if (notes != null) 'notes': notes,
    });
    return Registration.fromJson(json);
  }

  Future<Registration> updateStatus(String id, String status) async {
    final json = await _client.patch('/api/registrations/$id', body: {'status': status});
    return Registration.fromJson(json);
  }

  Future<void> cancel(String id) => _client.delete('/api/registrations/$id');
}

class FeedbackService {
  FeedbackService(this._client);

  final ApiClient _client;

  Future<List<Feedback>> fetchFeedback({
    String? courseId,
    String? eventId,
    String? personId,
  }) async {
    final rows = await _client.getList('/api/feedback', query: {
      if (courseId != null) 'courseId': courseId,
      if (eventId != null) 'eventId': eventId,
      if (personId != null) 'personId': personId,
      'limit': 100,
    });
    return rows
        .whereType<Map<String, dynamic>>()
        .map(Feedback.fromJson)
        .toList(growable: false);
  }

  Future<Feedback> create({
    required String personId,
    required String courseId,
    required int rating,
    String? eventId,
    String? comment,
  }) async {
    final json = await _client.post('/api/feedback', body: {
      'personId': personId,
      'courseId': courseId,
      'rating': rating,
      if (eventId != null) 'eventId': eventId,
      if (comment != null) 'comment': comment,
    });
    return Feedback.fromJson(json);
  }
}
