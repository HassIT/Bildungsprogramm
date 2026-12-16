import 'json_utils.dart';

/// Wissenstand eines Benutzers, berechnet aus seinen Wissensbaum-Zugriffen.
class KnowledgeLevel {
  const KnowledgeLevel({
    this.level = 'neu',
    this.label = 'Noch keine Kenntnisse',
    this.score = 0,
    this.visitedCount = 0,
    this.understoodCount = 0,
    this.difficultyCounts = const {},
  });

  final String level;
  final String label;
  final int score;
  final int visitedCount;
  final int understoodCount;
  final Map<String, int> difficultyCounts;

  int countFor(String difficulty) => difficultyCounts[difficulty] ?? 0;

  factory KnowledgeLevel.fromJson(Map<String, dynamic> json) {
    final counts = json['difficultyCounts'];
    final parsed = <String, int>{};
    if (counts is Map) {
      counts.forEach((key, value) {
        final n = value is num ? value.toInt() : int.tryParse('$value');
        if (n != null) parsed[key.toString()] = n;
      });
    }
    return KnowledgeLevel(
      level: readString(json['level'], 'neu'),
      label: readString(json['label'], 'Noch keine Kenntnisse'),
      score: readInt(json['score']),
      visitedCount: readInt(json['visitedCount']),
      understoodCount: readInt(json['understoodCount']),
      difficultyCounts: parsed,
    );
  }
}

class ChallengeOption {
  const ChallengeOption({required this.id, required this.text});

  final String id;
  final String text;

  factory ChallengeOption.fromJson(Map<String, dynamic> json) {
    return ChallengeOption(
      id: readString(json['id']),
      text: readString(json['text']),
    );
  }
}

class ChallengeQuestion {
  const ChallengeQuestion({
    required this.id,
    required this.type,
    required this.prompt,
    this.options = const [],
    this.difficulty,
    this.understood = false,
  });

  /// Signiertes Quiz-Token; wird zur serverseitigen Prüfung zurückgesendet.
  final String id;
  final String type;
  final String prompt;
  final List<ChallengeOption> options;
  final String? difficulty;
  final bool understood;

  factory ChallengeQuestion.fromJson(Map<String, dynamic> json) {
    return ChallengeQuestion(
      id: readString(json['id']),
      type: readString(json['type']),
      prompt: readString(json['prompt']),
      options: asMapList(json['options'])
          .map(ChallengeOption.fromJson)
          .toList(growable: false),
      difficulty: readStringOrNull(json['difficulty']),
      understood: json['understood'] == true,
    );
  }
}

class ChallengeOverview {
  const ChallengeOverview({
    this.knowledge = const KnowledgeLevel(),
    this.questions = const [],
  });

  final KnowledgeLevel knowledge;
  final List<ChallengeQuestion> questions;

  bool get isEmpty => questions.isEmpty;

  factory ChallengeOverview.fromJson(Map<String, dynamic> json) {
    return ChallengeOverview(
      knowledge: json['knowledge'] is Map
          ? KnowledgeLevel.fromJson(asMap(json['knowledge']))
          : const KnowledgeLevel(),
      questions: asMapList(json['questions'])
          .map(ChallengeQuestion.fromJson)
          .toList(growable: false),
    );
  }
}

class ChallengeAnswer {
  const ChallengeAnswer({
    required this.correct,
    required this.correctOptionId,
    required this.nodeId,
    required this.nodeTitle,
    required this.explanation,
    this.selectedOptionId,
  });

  final bool correct;
  final String correctOptionId;
  final int nodeId;
  final String nodeTitle;
  final String explanation;
  final String? selectedOptionId;

  factory ChallengeAnswer.fromJson(Map<String, dynamic> json) {
    return ChallengeAnswer(
      correct: json['correct'] == true,
      correctOptionId: readString(json['correctOptionId']),
      nodeId: readInt(json['nodeId']),
      nodeTitle: readString(json['nodeTitle']),
      explanation: readString(json['explanation']),
      selectedOptionId: readStringOrNull(json['selectedOptionId']),
    );
  }
}
