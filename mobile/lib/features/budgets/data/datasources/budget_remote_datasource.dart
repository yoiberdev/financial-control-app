import 'package:dio/dio.dart';

import '../../../../core/api/api_endpoints.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/budget_dto.dart';

/// Data source remoto para presupuestos (API)
abstract class BudgetRemoteDataSource {
  Future<List<BudgetDto>> getBudgets();
  Future<BudgetDto> getBudgetById(String id);
  Future<BudgetDto> createBudget(BudgetDto budget);
  Future<BudgetDto> updateBudget(BudgetDto budget);
  Future<void> deleteBudget(String id);
  Future<List<BudgetDto>> syncBudgets(List<BudgetDto> budgets);
}

/// Implementación de BudgetRemoteDataSource usando Dio
class BudgetRemoteDataSourceImpl implements BudgetRemoteDataSource {
  final Dio _dio;

  BudgetRemoteDataSourceImpl(this._dio);

  @override
  Future<List<BudgetDto>> getBudgets() async {
    try {
      final response = await _dio.get(ApiEndpoints.budgets);
      final data = response.data;

      List<dynamic> items;
      if (data is List) {
        items = data;
      } else if (data is Map) {
        items = (data['data'] as List<dynamic>?) ?? [];
      } else {
        return [];
      }

      return items
          .map((e) => BudgetDto.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  @override
  Future<BudgetDto> getBudgetById(String id) async {
    try {
      final response = await _dio.get(ApiEndpoints.budget(id));
      return BudgetDto.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  @override
  Future<BudgetDto> createBudget(BudgetDto budget) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.budgets,
        data: budget.toJson(),
      );
      return BudgetDto.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  @override
  Future<BudgetDto> updateBudget(BudgetDto budget) async {
    try {
      final response = await _dio.put(
        ApiEndpoints.budget(budget.id),
        data: budget.toJson(),
      );
      return BudgetDto.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  @override
  Future<void> deleteBudget(String id) async {
    try {
      await _dio.delete(ApiEndpoints.budget(id));
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  @override
  Future<List<BudgetDto>> syncBudgets(List<BudgetDto> budgets) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.syncBudgets,
        data: {'budgets': budgets.map((b) => b.toJson()).toList()},
      );

      final data = response.data as Map<String, dynamic>;
      final synced = (data['synced'] as List<dynamic>?) ?? [];

      return synced
          .map((e) => BudgetDto.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Exception _handleDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return NetworkException(e.message ?? 'Error de conexión');

      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode;
        final data = e.response?.data;
        String message = 'Error del servidor';

        if (data is Map<String, dynamic>) {
          message = data['message'] as String? ?? message;
        }

        if (statusCode == 404) {
          return NotFoundException(message);
        }
        if (statusCode == 422 || statusCode == 400) {
          return ValidationException(message);
        }

        return ServerException(message: message, statusCode: statusCode);

      default:
        return ServerException(message: e.message ?? 'Error desconocido');
    }
  }
}
