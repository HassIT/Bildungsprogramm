import '../models/models.dart';
import 'api_client.dart';

class EventService {
  EventService(this._client);

  final ApiClient _client;

  Future<List<CourseEvent>> fetchEvents({
    bool upcoming = false,
    String? query,
    String? courseId,
    String? status,
    int limit = 100,
  }) async {
    final rows = await _client.getList('/api/events', query: {
      if (upcoming) 'upcoming': 'true',
      if (query != null && query.trim().isNotEmpty) 'q': query.trim(),
      if (courseId != null) 'courseId': courseId,
      if (status != null) 'status': status,
      'limit': limit,
    });
    return rows
        .whereType<Map<String, dynamic>>()
        .map(CourseEvent.fromJson)
        .toList(growable: false);
  }

  Future<CourseEvent> fetchEvent(String id) async {
    final json = await _client.getObject('/api/events/$id');
    return CourseEvent.fromJson(json);
  }

  /// Eigene Anmeldung zu einem Termin abfragen.
  Future<EventBookingState> fetchMyBooking(String eventId) async {
    final json = await _client.getObject('/api/event-bookings/$eventId');
    return EventBookingState.fromJson(json);
  }

  /// Termin mit einem Klick anmelden (idempotent).
  Future<Registration> bookEvent(String eventId) async {
    final json = await _client.post('/api/event-bookings/$eventId');
    return Registration.fromJson(json);
  }

  /// Eigene Anmeldung zu einem Termin zurückziehen.
  Future<void> cancelEventBooking(String eventId) =>
      _client.delete('/api/event-bookings/$eventId');

  /// Sucht Adressen inkl. Koordinaten über die Geocoding-API.
  Future<List<GeoSearchResult>> searchAddress(String query) async {
    final rows = await _client.getList('/api/geocode', query: {
      'q': query.trim(),
    });
    return rows
        .whereType<Map<String, dynamic>>()
        .map(GeoSearchResult.fromJson)
        .toList(growable: false);
  }

  /// Legt eine neue Veranstaltung an (nur Admin).
  Future<CourseEvent> create(Map<String, dynamic> body) async {
    final json = await _client.post('/api/events', body: body);
    return CourseEvent.fromJson(json);
  }

  /// Aktualisiert eine Veranstaltung (nur Admin).
  Future<CourseEvent> update(String id, Map<String, dynamic> body) async {
    final json = await _client.patch('/api/events/$id', body: body);
    return CourseEvent.fromJson(json);
  }

  /// Löscht eine Veranstaltung (nur Admin, soft delete).
  Future<void> delete(String id) => _client.delete('/api/events/$id');
}
