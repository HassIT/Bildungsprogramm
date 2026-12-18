import 'json_utils.dart';

/// Ein Schuljahr, dem Inhalte nach Fach zugeordnet werden.
class SchoolYear {
  const SchoolYear({
    required this.id,
    required this.name,
    this.sprache = 'de',
    this.startDate,
    this.endDate,
    this.active = false,
    this.itemCount = 0,
  });

  final String id;
  final String name;
  final String sprache;
  final DateTime? startDate;
  final DateTime? endDate;
  final bool active;
  final int itemCount;

  String get dateRangeLabel {
    if (startDate == null && endDate == null) return '';
    String fmt(DateTime? value) {
      if (value == null) return '?';
      final day = value.day.toString().padLeft(2, '0');
      final month = value.month.toString().padLeft(2, '0');
      return '$day.$month.${value.year}';
    }

    return '${fmt(startDate)} – ${fmt(endDate)}';
  }

  factory SchoolYear.fromJson(Map<String, dynamic> json) {
    return SchoolYear(
      id: readString(json['id']),
      name: readString(json['name']),
      sprache: readString(json['sprache'], 'de'),
      startDate: readDate(json['startDate']),
      endDate: readDate(json['endDate']),
      active: readBool(json['active']),
      itemCount: readInt(json['itemCount']),
    );
  }
}

/// Ein Fach aus dem bestehenden Wissensbaum.
class SchoolSubject {
  const SchoolSubject({
    required this.id,
    required this.titel,
    this.parentId,
    this.parentTitle,
    this.beschreibung,
  });

  final int id;
  final String titel;
  final int? parentId;
  final String? parentTitle;
  final String? beschreibung;

  factory SchoolSubject.fromJson(Map<String, dynamic> json) {
    return SchoolSubject(
      id: readInt(json['id']),
      titel: readString(json['titel']),
      parentId: readIntOrNull(json['parentId']),
      parentTitle: readStringOrNull(json['parentTitle']),
      beschreibung: readStringOrNull(json['beschreibung']),
    );
  }
}

/// Ein Inhalt (Dokument, Video, Test oder Sonstiges) eines Schuljahres.
class SchoolYearItem {
  const SchoolYearItem({
    required this.id,
    required this.schoolYearId,
    required this.treeId,
    required this.contentType,
    required this.title,
    this.sprache = 'de',
    this.treeTitle,
    this.description,
    this.filePath,
    this.fileName,
    this.mimeType,
    this.fileSizeBytes,
    this.videoUrl,
    this.quizQuestionCount = 0,
  });

  final String id;
  final String schoolYearId;
  final int treeId;
  final String contentType;
  final String title;
  final String sprache;
  final String? treeTitle;
  final String? description;
  final String? filePath;
  final String? fileName;
  final String? mimeType;
  final int? fileSizeBytes;
  final String? videoUrl;
  final int quizQuestionCount;

  bool get hasFile => filePath != null && filePath!.isNotEmpty;
  bool get hasQuiz => quizQuestionCount > 0;
  bool get isVideo => contentType == 'video';
  bool get isTest => contentType == 'test';

  String get formattedSize {
    final size = fileSizeBytes;
    if (size == null || size <= 0) return '';
    if (size >= 1024 * 1024) {
      return '${(size / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    if (size >= 1024) return '${(size / 1024).toStringAsFixed(0)} KB';
    return '$size B';
  }

  factory SchoolYearItem.fromJson(Map<String, dynamic> json) {
    return SchoolYearItem(
      id: readString(json['id']),
      schoolYearId: readString(json['schoolYearId']),
      treeId: readInt(json['treeId']),
      treeTitle: readStringOrNull(json['treeTitle']),
      contentType: readString(json['contentType'], 'dokument'),
      title: readString(json['title']),
      sprache: readString(json['sprache'], 'de'),
      description: readStringOrNull(json['description']),
      filePath: readStringOrNull(json['filePath']),
      fileName: readStringOrNull(json['fileName']),
      mimeType: readStringOrNull(json['mimeType']),
      fileSizeBytes: readIntOrNull(json['fileSizeBytes']),
      videoUrl: readStringOrNull(json['videoUrl']),
      quizQuestionCount: readInt(json['quizQuestionCount']),
    );
  }
}

/// Antwortmöglichkeit einer Quizfrage.
class SchoolQuizOption {
  const SchoolQuizOption({
    required this.id,
    required this.text,
    this.correct,
  });

  final int id;
  final String text;
  final bool? correct;

  factory SchoolQuizOption.fromJson(Map<String, dynamic> json) {
    return SchoolQuizOption(
      id: readInt(json['id']),
      text: readString(json['text']),
      correct: json['correct'] == null ? null : readBool(json['correct']),
    );
  }
}

/// Quizfrage eines Tests.
class SchoolQuizQuestion {
  const SchoolQuizQuestion({
    required this.id,
    required this.prompt,
    this.explanation,
    this.options = const [],
  });

  final int id;
  final String prompt;
  final String? explanation;
  final List<SchoolQuizOption> options;

  factory SchoolQuizQuestion.fromJson(Map<String, dynamic> json) {
    return SchoolQuizQuestion(
      id: readInt(json['id']),
      prompt: readString(json['prompt']),
      explanation: readStringOrNull(json['explanation']),
      options: asMapList(json['options'])
          .map(SchoolQuizOption.fromJson)
          .toList(growable: false),
    );
  }
}

class SchoolQuizQuestionResult {
  const SchoolQuizQuestionResult({
    required this.questionId,
    required this.prompt,
    required this.correct,
    this.explanation,
    this.selectedOptionId,
    this.correctOptionId,
  });

  final int questionId;
  final String prompt;
  final bool correct;
  final String? explanation;
  final int? selectedOptionId;
  final int? correctOptionId;

  factory SchoolQuizQuestionResult.fromJson(Map<String, dynamic> json) {
    return SchoolQuizQuestionResult(
      questionId: readInt(json['questionId']),
      prompt: readString(json['prompt']),
      correct: json['correct'] == true,
      explanation: readStringOrNull(json['explanation']),
      selectedOptionId: readIntOrNull(json['selectedOptionId']),
      correctOptionId: readIntOrNull(json['correctOptionId']),
    );
  }
}

class SchoolQuizAttemptResult {
  const SchoolQuizAttemptResult({
    required this.itemId,
    required this.title,
    required this.total,
    required this.correctCount,
    required this.scorePercent,
    this.results = const [],
  });

  final String itemId;
  final String title;
  final int total;
  final int correctCount;
  final int scorePercent;
  final List<SchoolQuizQuestionResult> results;

  factory SchoolQuizAttemptResult.fromJson(Map<String, dynamic> json) {
    return SchoolQuizAttemptResult(
      itemId: readString(json['itemId']),
      title: readString(json['title']),
      total: readInt(json['total']),
      correctCount: readInt(json['correctCount']),
      scorePercent: readInt(json['scorePercent']),
      results: asMapList(json['results'])
          .map(SchoolQuizQuestionResult.fromJson)
          .toList(growable: false),
    );
  }
}
