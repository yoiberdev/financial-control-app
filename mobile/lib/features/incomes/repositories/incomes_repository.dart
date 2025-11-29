import '../../../core/api/api_client.dart';
import '../../../shared/models/income_model.dart';

class IncomesRepository {
  final ApiClient _apiClient;

  IncomesRepository(this._apiClient);

  Future<List<Income>> getIncomes() async {
    final response = await _apiClient.get('/incomes');
    final List<dynamic> data = response['data'];
    return data.map((json) => Income.fromJson(json)).toList();
  }

  Future<Income> createIncome(Map<String, dynamic> data) async {
    final response = await _apiClient.post('/incomes', data);
    return Income.fromJson(response['data']);
  }

  Future<void> deleteIncome(String id) async {
    await _apiClient.delete('/incomes/$id');
  }

  Future<Income> updateIncome(String id, Map<String, dynamic> data) async {
    final response = await _apiClient.patch('/incomes/$id', data);
    return Income.fromJson(response['data']);
  }

  Future<List<Income>> getRecurringIncomes() async {
    final response = await _apiClient.get('/incomes/recurring');
    final List<dynamic> data = response['data'];
    return data.map((json) => Income.fromJson(json)).toList();
  }

  Future<Income> stopRecurringIncome(String id) async {
    final response = await _apiClient.patch('/incomes/$id/stop-recurring', {});
    return Income.fromJson(response['data']);
  }
}
