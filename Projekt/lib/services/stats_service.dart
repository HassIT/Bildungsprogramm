import '../models/models.dart';
import 'api_client.dart';

class StatsService {
  StatsService(this._client);

  final ApiClient _client;

  Future<ProgrammeStats> fetchStats() async {
    final json = await _client.getObject('/api/stats');
    return ProgrammeStats.fromJson(json);
  }
}
