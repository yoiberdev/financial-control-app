import '../../../core/api/api_client.dart';
import '../../../shared/models/saving_goal_model.dart';

class SavingsRepository {
  final ApiClient _apiClient;

  SavingsRepository(this._apiClient);

  Future<List<SavingGoal>> getSavings() async {
    final response = await _apiClient.get('/savings');
    final List<dynamic> data = response['data'];
    return data.map((json) => SavingGoal.fromJson(json)).toList();
  }

  Future<SavingGoal> createSavingGoal(Map<String, dynamic> data) async {
    final response = await _apiClient.post('/savings', data);
    return SavingGoal.fromJson(response['data']);
  }

  Future<SavingGoal> updateSavingGoal(String id, Map<String, dynamic> data) async {
    final response = await _apiClient.patch('/savings/$id', data);
    return SavingGoal.fromJson(response['data']);
  }

  Future<void> deleteSavingGoal(String id) async {
    await _apiClient.delete('/savings/$id');
  }
}
