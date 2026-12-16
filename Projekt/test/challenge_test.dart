import 'package:flutter_test/flutter_test.dart';

import 'package:bildungsprogramm_app/models/models.dart';

void main() {
  group('Wissen-Challenge-Modelle', () {
    test('KnowledgeNode parst kapiert-Status und Zugriffszahl', () {
      final node = KnowledgeNode.fromJson({
        'id': 12,
        'titel': 'Newtonsche Gesetze (Skript)',
        'beschreibung': 'Einführung in die drei Grundgesetze der Bewegung.',
        'schwierigkeit': 'basis',
        'viewCount': 3,
        'understood': true,
      });
      expect(node.id, 12);
      expect(node.viewCount, 3);
      expect(node.understood, isTrue);

      final untouched = KnowledgeNode.fromJson({'id': 10, 'titel': 'Physik'});
      expect(untouched.viewCount, 0);
      expect(untouched.understood, isFalse);
    });

    test('ChallengeOverview parst Wissenstand und Fragen', () {
      final overview = ChallengeOverview.fromJson({
        'knowledge': {
          'level': 'fortgeschritten',
          'label': 'Fortgeschritten',
          'score': 9,
          'visitedCount': 4,
          'understoodCount': 2,
          'difficultyCounts': {
            'basis': 2,
            'fortgeschritten': 1,
            'experte': 0,
            'unbekannt': 1,
          },
        },
        'questions': [
          {
            'id': 'signed.token',
            'type': 'title-to-description',
            'prompt': 'Welche Beschreibung passt zum Wissensknoten „Mechanik“?',
            'difficulty': 'basis',
            'understood': true,
            'options': [
              {'id': 'A', 'text': 'Bewegung von Körpern und Wirkung von Kräften.'},
              {'id': 'B', 'text': 'Lehre vom Aufbau der Atome.'},
              {'id': 'C', 'text': 'Licht, Linsen und optische Phänomene.'},
              {'id': 'D', 'text': 'Wärmelehre und Zustandsgrößen.'},
            ],
          },
        ],
      });

      expect(overview.isEmpty, isFalse);
      expect(overview.knowledge.level, 'fortgeschritten');
      expect(overview.knowledge.countFor('basis'), 2);
      expect(overview.knowledge.countFor('unbekannt'), 1);
      expect(overview.knowledge.countFor('fehlt'), 0);

      final question = overview.questions.single;
      expect(question.id, 'signed.token');
      expect(question.difficulty, 'basis');
      expect(question.understood, isTrue);
      expect(question.options, hasLength(4));
      expect(question.options.first.id, 'A');
      expect(question.options.last.text, 'Wärmelehre und Zustandsgrößen.');
    });

    test('leere Challenge hat keine Fragen', () {
      final overview = ChallengeOverview.fromJson({
        'knowledge': {
          'level': 'neu',
          'label': 'Noch keine Kenntnisse',
          'score': 0,
          'visitedCount': 0,
          'understoodCount': 0,
          'difficultyCounts': {},
        },
        'questions': [],
      });
      expect(overview.isEmpty, isTrue);
      expect(overview.knowledge.score, 0);
    });

    test('ChallengeAnswer parst serverseitige Auswertung', () {
      final answer = ChallengeAnswer.fromJson({
        'correct': false,
        'correctOptionId': 'B',
        'selectedOptionId': 'A',
        'nodeId': 11,
        'nodeTitle': 'Mechanik',
        'explanation': '„Mechanik“: Bewegung von Körpern und Wirkung von Kräften.',
      });
      expect(answer.correct, isFalse);
      expect(answer.correctOptionId, 'B');
      expect(answer.selectedOptionId, 'A');
      expect(answer.nodeId, 11);
      expect(answer.nodeTitle, 'Mechanik');
      expect(answer.explanation, contains('Mechanik'));
    });
  });
}
