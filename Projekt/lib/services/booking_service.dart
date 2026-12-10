import '../models/models.dart';
import 'api_client.dart';

/// Kurs-Buchungen des angemeldeten Benutzers.
class BookingService {
  BookingService(this._client);

  final ApiClient _client;

  Future<List<CourseBooking>> fetchMine() async {
    final rows = await _client.getList('/api/bookings');
    return rows
        .whereType<Map<String, dynamic>>()
        .map(CourseBooking.fromJson)
        .toList(growable: false);
  }

  Future<CourseBooking> book(String courseId) async {
    final json = await _client.post('/api/bookings/$courseId');
    return CourseBooking.fromJson(json);
  }

  Future<void> cancel(String courseId) =>
      _client.delete('/api/bookings/$courseId');
}
