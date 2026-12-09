import 'json_utils.dart';

class CourseEvent {
  const CourseEvent({
    required this.id,
    required this.title,
    required this.courseId,
    this.courseName,
    this.description,
    this.location,
    this.startTime,
    this.endTime,
    this.maxParticipants = 0,
    this.registeredCount = 0,
    this.status = 'geplant',
  });

  final String id;
  final String title;
  final String courseId;
  final String? courseName;
  final String? description;
  final String? location;
  final DateTime? startTime;
  final DateTime? endTime;
  final int maxParticipants;
  final int registeredCount;
  final String status;

  bool get isUpcoming {
    final start = startTime;
    return start != null && start.isAfter(DateTime.now());
  }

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
      location: readStringOrNull(json['location']),
      startTime: readDate(json['startTime']),
      endTime: readDate(json['endTime']),
      maxParticipants: readInt(json['maxParticipants']),
      registeredCount: readInt(json['registeredCount']),
      status: readString(json['status'], 'geplant'),
    );
  }
}
