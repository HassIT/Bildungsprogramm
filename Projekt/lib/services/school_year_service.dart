import 'dart:convert';

import 'package:dio/dio.dart';

import '../models/models.dart';
import 'api_client.dart';

/// API-Zugriff auf Schuljahre, Fächer und deren Inhalte.
class SchoolYearService {
  SchoolYearService(this._client);

  final ApiClient _client;

  Future<List<SchoolYear>> fetchSchoolYears({String? sprache}) async {
    final rows = await _client.getList(
      '/api/school-years',
      query: {
        if (sprache != null && sprache.isNotEmpty) 'sprache': sprache,
      },
    );
    return rows
        .whereType<Map<String, dynamic>>()
        .map(SchoolYear.fromJson)
        .toList(growable: false);
  }

  Future<List<SchoolSubject>> fetchSubjects() async {
    final rows = await _client.getList('/api/school-years/subjects');
    return rows
        .whereType<Map<String, dynamic>>()
        .map(SchoolSubject.fromJson)
        .toList(growable: false);
  }

  Future<SchoolYear> createSchoolYear({
    required String name,
    String sprache = 'de',
    String? startDate,
    String? endDate,
    bool active = false,
  }) async {
    final json = await _client.post('/api/school-years', body: {
      'name': name,
      'sprache': sprache,
      if (startDate != null) 'startDate': startDate,
      if (endDate != null) 'endDate': endDate,
      'active': active,
    });
    return SchoolYear.fromJson(json);
  }

  Future<SchoolYear> updateSchoolYear(String id, Map<String, dynamic> body) async {
    final json = await _client.patch('/api/school-years/$id', body: body);
    return SchoolYear.fromJson(json);
  }

  Future<void> deleteSchoolYear(String id) => _client.delete('/api/school-years/$id');

  Future<List<SchoolYearItem>> fetchItems(
    String schoolYearId, {
    int? treeId,
    String? contentType,
    String? sprache,
  }) async {
    final rows = await _client.getList(
      '/api/school-years/$schoolYearId/items',
      query: {
        if (treeId != null) 'treeId': treeId,
        if (contentType != null && contentType.isNotEmpty) 'contentType': contentType,
        if (sprache != null && sprache.isNotEmpty) 'sprache': sprache,
      },
    );
    return rows
        .whereType<Map<String, dynamic>>()
        .map(SchoolYearItem.fromJson)
        .toList(growable: false);
  }

  MultipartFile _multipart(PickedFile file) => MultipartFile.fromBytes(
        file.bytes,
        filename: file.name,
        contentType: DioMediaType.parse(file.mimeType),
      );

  Future<SchoolYearItem> createItem(
    String schoolYearId, {
    required String contentType,
    required int treeId,
    required String title,
    String sprache = 'de',
    String? description,
    String? videoUrl,
    List<Map<String, dynamic>>? quiz,
    PickedFile? file,
  }) async {
    final json = await _client.postMultipart(
      '/api/school-years/$schoolYearId/items',
      fields: {
        'contentType': contentType,
        'treeId': '$treeId',
        'title': title,
        'sprache': sprache,
        if (description != null && description.trim().isNotEmpty)
          'description': description.trim(),
        if (videoUrl != null && videoUrl.trim().isNotEmpty) 'videoUrl': videoUrl.trim(),
        if (quiz != null && quiz.isNotEmpty) 'quiz': jsonEncode(quiz),
      },
      files: {
        if (file != null) 'file': [_multipart(file)],
      },
    );
    return SchoolYearItem.fromJson(json);
  }

  Future<SchoolYearItem> fetchItem(String schoolYearId, String itemId) async {
    final json = await _client.getObject('/api/school-years/$schoolYearId/items/$itemId');
    return SchoolYearItem.fromJson(json);
  }

  /// Lädt die Quizfragen inklusive korrekter Antworten (nur für Bearbeiter).
  Future<List<dynamic>> fetchQuizDraftsForEditing(
    String schoolYearId,
    String itemId,
  ) async {
    final json = await _client.getObject('/api/school-years/$schoolYearId/items/$itemId');
    return json['quiz'] is List ? json['quiz'] as List : const [];
  }

  Future<SchoolYearItem> updateItem(
    String schoolYearId,
    String itemId,
    Map<String, dynamic> body,
  ) async {
    final json = await _client.patch(
      '/api/school-years/$schoolYearId/items/$itemId',
      body: body,
    );
    return SchoolYearItem.fromJson(json);
  }

  Future<SchoolYearItem> uploadItemFile(
    String schoolYearId,
    String itemId,
    PickedFile file, {
    String? contentType,
  }) async {
    final json = await _client.postMultipart(
      '/api/school-years/$schoolYearId/items/$itemId/file',
      fields: {
        if (contentType != null) 'contentType': contentType,
      },
      files: {
        'file': [_multipart(file)],
      },
    );
    return SchoolYearItem.fromJson(json);
  }

  Future<SchoolYearItem> removeItemFile(String schoolYearId, String itemId) async {
    final json = await _client.deleteObject('/api/school-years/$schoolYearId/items/$itemId/file');
    return SchoolYearItem.fromJson(json);
  }

  Future<void> deleteItem(String schoolYearId, String itemId) =>
      _client.delete('/api/school-years/$schoolYearId/items/$itemId');

  Future<DocumentPreview> fetchItemPreview(String schoolYearId, String itemId) async {
    final json = await _client.getObject(
      '/api/school-years/$schoolYearId/items/$itemId/preview',
    );
    return DocumentPreview.fromJson(json, baseUrl: _client.baseUrl);
  }

  Future<List<SchoolQuizQuestion>> fetchQuiz(String schoolYearId, String itemId) async {
    final json = await _client.getObject(
      '/api/school-years/$schoolYearId/items/$itemId/quiz',
    );
    return (json['questions'] is List ? json['questions'] as List : const [])
        .whereType<Map<String, dynamic>>()
        .map(SchoolQuizQuestion.fromJson)
        .toList(growable: false);
  }

  Future<SchoolQuizAttemptResult> attemptQuiz(
    String schoolYearId,
    String itemId,
    Map<int, int> answers,
  ) async {
    final json = await _client.post(
      '/api/school-years/$schoolYearId/items/$itemId/quiz/attempt',
      body: {
        'answers': [
          for (final entry in answers.entries)
            {'questionId': entry.key, 'optionId': entry.value},
        ],
      },
    );
    return SchoolQuizAttemptResult.fromJson(json);
  }

  String? mediaUrl(String? path) {
    if (path == null || path.trim().isEmpty) return null;
    return '${_client.baseUrl}/api/media/$path';
  }
}
