import 'json_utils.dart';

/// Zusammenfassung der Rückmeldungen zu einem Kurs oder Event.
class FeedbackSummary {
  const FeedbackSummary({this.count = 0, this.averageRating});

  final int count;
  final double? averageRating;

  factory FeedbackSummary.fromJson(Map<String, dynamic> json) {
    return FeedbackSummary(
      count: readInt(json['count']),
      averageRating: readDoubleOrNull(json['averageRating']),
    );
  }
}
