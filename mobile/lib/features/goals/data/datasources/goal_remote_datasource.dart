import 'package:dio/dio.dart';

import '../../../../core/api/api_endpoints.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/goal_dto.dart';

/// Data source remoto para metas (API)
abstract class GoalRemoteDataSource {
  /// Obtiene todas las metas del servidor
  Future<List<GoalDto>> getGoals();

  /// Obtiene una meta por ID
  Future<GoalDto> getGoalById(String id);

  /// Crea una meta en el servidor
  Future<GoalDto> createGoal(GoalDto goal);

  /// Actualiza una meta en el servidor
  Future<GoalDto> updateGoal(GoalDto goal);

  /// Elimina una meta del servidor
  Future<void> deleteGoal(String id);

  /// Deposita dinero en una meta
  Future<GoalDto> depositToGoal(String goalId, double amount, String? note);

  /// Retira dinero de una meta
  Future<GoalDto> withdrawFromGoal(String goalId, double amount, String? note);

  /// Sincroniza metas con el servidor
  Future<List<GoalDto>> syncGoals(List<GoalDto> goals);
}

/// Implementación de GoalRemoteDataSource usando Dio
class GoalRemoteDataSourceImpl implements GoalRemoteDataSource {
  final Dio _dio;

  GoalRemoteDataSourceImpl(this._dio);

  @override
  Future<List<GoalDto>> getGoals() async {
    try {
      final response = await _dio.get(ApiEndpoints.goals);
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
          .map((e) => GoalDto.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  @override
  Future<GoalDto> getGoalById(String id) async {
    try {
      final response = await _dio.get(ApiEndpoints.goal(id));
      return GoalDto.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  @override
  Future<GoalDto> createGoal(GoalDto goal) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.goals,
        data: goal.toJson(),
      );
      return GoalDto.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  @override
  Future<GoalDto> updateGoal(GoalDto goal) async {
    try {
      final response = await _dio.put(
        ApiEndpoints.goal(goal.id),
        data: goal.toJson(),
      );
      return GoalDto.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  @override
  Future<void> deleteGoal(String id) async {
    try {
      await _dio.delete(ApiEndpoints.goal(id));
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  @override
  Future<GoalDto> depositToGoal(String goalId, double amount, String? note) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.goalDeposit(goalId),
        data: {
          'amount': amount,
          if (note != null) 'note': note,
        },
      );
      return GoalDto.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  @override
  Future<GoalDto> withdrawFromGoal(String goalId, double amount, String? note) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.goalWithdraw(goalId),
        data: {
          'amount': amount,
          if (note != null) 'note': note,
        },
      );
      return GoalDto.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  @override
  Future<List<GoalDto>> syncGoals(List<GoalDto> goals) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.syncGoals,
        data: {'goals': goals.map((g) => g.toJson()).toList()},
      );

      final data = response.data as Map<String, dynamic>;
      final synced = (data['synced'] as List<dynamic>?) ?? [];

      return synced
          .map((e) => GoalDto.fromJson(e as Map<String, dynamic>))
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

        if (statusCode == 401) {
          return UnauthorizedException(message);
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

/// Excepción de no autorizado
class UnauthorizedException implements Exception {
  final String message;
  const UnauthorizedException(this.message);
}
