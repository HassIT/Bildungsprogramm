import 'json_utils.dart';

/// Buchung eines Kurses durch einen angemeldeten Benutzer.
class CourseBooking {
  const CourseBooking({
    required this.id,
    required this.courseId,
    required this.courseName,
    this.status = 'gebucht',
    this.createdAt,
  });

  final String id;
  final String courseId;
  final String courseName;
  final String status;
  final DateTime? createdAt;

  factory CourseBooking.fromJson(Map<String, dynamic> json) {
    return CourseBooking(
      id: readString(json['id']),
      courseId: readString(json['courseId']),
      courseName: readString(json['courseName']),
      status: readString(json['status'], 'gebucht'),
      createdAt: readDate(json['createdAt']),
    );
  }
}
