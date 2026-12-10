import 'package:flutter_test/flutter_test.dart';
import 'package:bildungsprogramm_app/models/feedback_summary.dart';

void main() {
  group('FeedbackSummary', () {
    test('fromJson mit allen Feldern', () {
      final json = {
        'count': 10,
        'averageRating': 4.5,
      };
      final summary = FeedbackSummary.fromJson(json);
      expect(summary.count, 10);
      expect(summary.averageRating, closeTo(4.5, 0.001));
    });

    test('fromJson mit nur count', () {
      final json = {'count': 5};
      final summary = FeedbackSummary.fromJson(json);
      expect(summary.count, 5);
      expect(summary.averageRating, isNull);
    });

    test('fromJson ohne Felder', () {
      final json = <String, dynamic>{};
      final summary = FeedbackSummary.fromJson(json);
      expect(summary.count, 0);
      expect(summary.averageRating, isNull);
    });

    test('Default-Werte', () {
      const summary = FeedbackSummary();
      expect(summary.count, 0);
      expect(summary.averageRating, isNull);
    });

    test('Konstruktor mit Werten', () {
      const summary = FeedbackSummary(count: 20, averageRating: 3.8);
      expect(summary.count, 20);
      expect(summary.averageRating, closeTo(3.8, 0.001));
    });
  });
}
