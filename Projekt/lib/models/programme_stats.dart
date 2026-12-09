import 'feedback_summary.dart';
import 'json_utils.dart';

class ProgrammeStats {
  const ProgrammeStats({
    this.courses = 0,
    this.upcomingEvents = 0,
    this.persons = 0,
    this.treeNodes = 0,
    this.videos = 0,
    this.notes = 0,
    this.registrations = 0,
    this.feedback,
  });

  final int courses;
  final int upcomingEvents;
  final int persons;
  final int treeNodes;
  final int videos;
  final int notes;
  final int registrations;
  final FeedbackSummary? feedback;

  factory ProgrammeStats.fromJson(Map<String, dynamic> json) {
    return ProgrammeStats(
      courses: readInt(json['courses']),
      upcomingEvents: readInt(json['upcomingEvents']),
      persons: readInt(json['persons']),
      treeNodes: readInt(json['treeNodes']),
      videos: readInt(json['videos']),
      notes: readInt(json['notes']),
      registrations: readInt(json['registrations']),
      feedback: json['feedback'] is Map
          ? FeedbackSummary.fromJson(asMap(json['feedback']))
          : null,
    );
  }
}
