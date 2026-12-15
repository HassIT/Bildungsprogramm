import 'course_event.dart';
import 'feedback_summary.dart';
import 'json_utils.dart';
import 'learning_material.dart';

class Course {
  const Course({
    required this.id,
    required this.name,
    this.description,
    this.category = 'allgemein',
    this.categoryId,
    this.categoryStatus,
    this.targetGroup = 'alle',
    this.maxParticipants = 0,
    this.minAge = 0,
    this.maxAge = 0,
    this.status = 'geplant',
    this.createdBy,
    this.creatorName,
    this.createdAt,
    this.eventCount,
    this.events = const [],
    this.materials = const [],
    this.feedback,
    this.bookingCount = 0,
    this.bookedByMe = false,
  });

  final String id;
  final String name;
  final String? description;
  final String category;
  final int? categoryId;
  final String? categoryStatus;
  final String targetGroup;
  final int maxParticipants;
  final int minAge;
  final int maxAge;
  final String status;
  final int? createdBy;
  final String? creatorName;
  final DateTime? createdAt;
  final int? eventCount;
  final List<CourseEvent> events;
  final List<LearningMaterial> materials;
  final FeedbackSummary? feedback;
  final int bookingCount;
  final bool bookedByMe;

  bool get isActive => status == 'geplant';

  bool get isClosed => status == 'geschlossen';

  bool get isCancelled => status == 'abgesagt';

  bool get isCategoryPending => categoryStatus == 'in_pruefung';

  factory Course.fromJson(Map<String, dynamic> json) {
    return Course(
      id: readString(json['id']),
      name: readString(json['name']),
      description: readStringOrNull(json['description']),
      category: readString(json['category'], 'allgemein'),
      categoryId: readIntOrNull(json['categoryId']),
      categoryStatus: readStringOrNull(json['categoryStatus']),
      targetGroup: readString(json['targetGroup'], 'alle'),
      maxParticipants: readInt(json['maxParticipants']),
      minAge: readInt(json['minAge']),
      maxAge: readInt(json['maxAge']),
      status: readString(json['status'], 'geplant'),
      createdBy: readIntOrNull(json['createdBy']),
      creatorName: readStringOrNull(json['creatorName']),
      createdAt: readDate(json['createdAt']),
      eventCount: readIntOrNull(json['eventCount']),
      events: asMapList(json['events'])
          .map(CourseEvent.fromJson)
          .toList(growable: false),
      materials: asMapList(json['materials'])
          .map(LearningMaterial.fromJson)
          .toList(growable: false),
      feedback: json['feedback'] is Map
          ? FeedbackSummary.fromJson(asMap(json['feedback']))
          : null,
      bookingCount: readInt(json['bookingCount']),
      bookedByMe: readBool(json['bookedByMe']),
    );
  }
}
