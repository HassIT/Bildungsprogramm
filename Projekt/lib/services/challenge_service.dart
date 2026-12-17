import '../models/models.dart';
import 'api_client.dart';

/// Wissen-Challenge: Wissenstand abrufen, Fragen laden und Antworten prüfen.
class ChallengeService {
  ChallengeService(this._client);

  final ApiClient _client;

  Future<ChallengeOverview> fetchChallenge({int count = 5, String? groupId}) async {
    final json = await _client.getObject(
      '/api/challenge',
      query: {
        'count': count,
        if (groupId != null && groupId.isNotEmpty) 'groupId': groupId,
      },
    );
    return ChallengeOverview.fromJson(json);
  }

  Future<ChallengeAnswer> answer({
    required String token,
    required String optionId,
  }) async {
    final json = await _client.post(
      '/api/challenge/answer',
      body: {'token': token, 'optionId': optionId},
    );
    return ChallengeAnswer.fromJson(json);
  }
}
