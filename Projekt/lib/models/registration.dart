import 'json_utils.dart';

class Registration {
  const Registration({
    required this.id,
    required this.personId,
    required this.eventId,
    this.status = 'angemeldet',
    this.personName,
    this.eventTitle,
    this.startTime,
    this.notes,
    this.registeredAt,
  });

  final String id;
  final String personId;
  final String eventId;
  final String status;
  final String? personName;
  final String? eventTitle;
  final DateTime? startTime;
  final String? notes;
  final DateTime? registeredAt;

  factory Registration.fromJson(Map<String, dynamic> json) {
    return Registration(
      id: readString(json['id']),
      personId: readString(json['personId']),
      eventId: readString(json['eventId']),
      status: readString(json['status'], 'angemeldet'),
      personName: readStringOrNull(json['personName']),
      eventTitle: readStringOrNull(json['eventTitle']),
      startTime: readDate(json['startTime']),
      notes: readStringOrNull(json['notes']),
      registeredAt: readDate(json['registeredAt']),
    );
  }
}

class Feedback {
  const Feedback({
    required this.id,
    required this.personId,
    required this.courseId,
    this.eventId,
    this.rating = 0,
    this.comment,
    this.personName,
    this.courseName,
    this.createdAt,
  });

  final String id;
  final String personId;
  final String courseId;
  final String? eventId;
  final int rating;
  final String? comment;
  final String? personName;
  final String? courseName;
  final DateTime? createdAt;

  factory Feedback.fromJson(Map<String, dynamic> json) {
    return Feedback(
      id: readString(json['id']),
      personId: readString(json['personId']),
      courseId: readString(json['courseId']),
      eventId: readStringOrNull(json['eventId']),
      rating: readInt(json['rating']),
      comment: readStringOrNull(json['comment']),
      personName: readStringOrNull(json['personName']),
      courseName: readStringOrNull(json['courseName']),
      createdAt: readDate(json['createdAt']),
    );
  }
}
