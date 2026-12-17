import 'event_document.dart';
import 'json_utils.dart';

class CourseEvent {
  const CourseEvent({
    required this.id,
    required this.title,
    required this.courseId,
    this.courseName,
    this.description,
    this.thumbnailPath,
    this.location,
    this.address,
    this.latitude,
    this.longitude,
    this.distanceKm,
    this.startTime,
    this.endTime,
    this.maxParticipants = 0,
    this.registeredCount = 0,
    this.status = 'geplant',
    this.documents = const [],
  });

  final String id;
  final String title;
  final String courseId;
  final String? courseName;
  final String? description;
  final String? thumbnailPath;
  final String? location;
  final String? address;
  final double? latitude;
  final double? longitude;
  final double? distanceKm;
  final DateTime? startTime;
  final DateTime? endTime;
  final int maxParticipants;
  final int registeredCount;
  final String status;
  final List<EventDocument> documents;

  bool get isUpcoming {
    final start = startTime;
    return start != null && start.isAfter(DateTime.now());
  }

  /// Echtes Geopositions-Paar, sofern hinterlegt.
  bool get hasCoordinates => latitude != null && longitude != null;

  /// Entfernung zum gewählten Suchstandort (falls vom Server berechnet).
  String? get distanceLabel {
    final distance = distanceKm;
    if (distance == null) return null;
    if (distance < 1) return '< 1 km';
    if (distance < 10) return '${distance.toStringAsFixed(1).replaceAll('.', ',')} km';
    return '${distance.round()} km';
  }

  /// Bevorzugt die vollständige Adresse, sonst den Raum/Ort.
  String? get place => (address != null && address!.trim().isNotEmpty)
      ? address
      : location;

  double get utilisation {
    if (maxParticipants <= 0) return 0;
    return (registeredCount / maxParticipants).clamp(0, 1).toDouble();
  }

  factory CourseEvent.fromJson(Map<String, dynamic> json) {
    return CourseEvent(
      id: readString(json['id']),
      title: readString(json['title']),
      courseId: readString(json['courseId']),
      courseName: readStringOrNull(json['courseName']),
      description: readStringOrNull(json['description']),
      thumbnailPath: readStringOrNull(json['thumbnailPath']),
      location: readStringOrNull(json['location']),
      address: readStringOrNull(json['address']),
      latitude: readDoubleOrNull(json['latitude']),
      longitude: readDoubleOrNull(json['longitude']),
      distanceKm: readDoubleOrNull(json['distanceKm']),
      startTime: readDate(json['startTime']),
      endTime: readDate(json['endTime']),
      maxParticipants: readInt(json['maxParticipants']),
      registeredCount: readInt(json['registeredCount']),
      status: readString(json['status'], 'geplant'),
      documents: asMapList(json['documents'])
          .map(EventDocument.fromJson)
          .toList(growable: false),
    );
  }
}
