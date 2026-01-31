import 'package:dio/dio.dart';

import '../../../../core/api/api_endpoints.dart';
import '../../../../core/errors/exceptions.dart';
import '../../domain/entities/transaction.dart';
import '../models/transaction_dto.dart';

/// Data source remoto para transacciones (API)
abstract class TransactionRemoteDataSource {
  /// Obtiene transacciones del servidor
  Future<List<TransactionDto>> getTransactions({
    TransactionFilter? filter,
    int? limit,
    int? offset,
  });

  /// Obtiene una transacción por ID
  Future<TransactionDto> getTransactionById(String id);

  /// Crea una transacción en el servidor
  Future<TransactionDto> createTransaction(TransactionDto transaction);

  /// Actualiza una transacción en el servidor
  Future<TransactionDto> updateTransaction(TransactionDto transaction);

  /// Elimina una transacción del servidor
  Future<void> deleteTransaction(String id);

  /// Sincroniza transacciones con el servidor
  Future<List<TransactionDto>> syncTransactions(List<TransactionDto> transactions);

  /// Obtiene resumen de transacciones
  Future<TransactionSummaryDto> getTransactionSummary({
    DateTime? startDate,
    DateTime? endDate,
  });

  /// Detiene la recurrencia de una transacción
  Future<TransactionDto> stopRecurrence(String id);
}

/// Implementación de TransactionRemoteDataSource usando Dio
class TransactionRemoteDataSourceImpl implements TransactionRemoteDataSource {
  final Dio _dio;

  TransactionRemoteDataSourceImpl(this._dio);

  @override
  Future<List<TransactionDto>> getTransactions({
    TransactionFilter? filter,
    int? limit,
    int? offset,
  }) async {
    try {
      // Construir query params
      final queryParams = <String, dynamic>{};
      if (limit != null) queryParams['limit'] = limit;
      if (offset != null) queryParams['offset'] = offset;

      if (filter != null) {
        if (filter.type != null) {
          queryParams['type'] = filter.type!.isExpense ? 'expense' : 'income';
        }
        if (filter.categoryId != null) {
          queryParams['categoryId'] = filter.categoryId;
        }
        if (filter.startDate != null) {
          queryParams['startDate'] = filter.startDate!.toIso8601String();
        }
        if (filter.endDate != null) {
          queryParams['endDate'] = filter.endDate!.toIso8601String();
        }
        if (filter.isRecurring != null) {
          queryParams['isRecurring'] = filter.isRecurring;
        }
      }

      // Unified /transactions endpoint
      final response = await _dio.get(
        ApiEndpoints.transactions,
        queryParameters: queryParams,
      );

      return _parseTransactionList(response.data);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  @override
  Future<TransactionDto> getTransactionById(String id) async {
    try {
      final response = await _dio.get(ApiEndpoints.transaction(id));
      return TransactionDto.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  @override
  Future<TransactionDto> createTransaction(TransactionDto transaction) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.transactions,
        data: transaction.toJson(),
      );

      return TransactionDto.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  @override
  Future<TransactionDto> updateTransaction(TransactionDto transaction) async {
    try {
      final response = await _dio.put(
        ApiEndpoints.transaction(transaction.id),
        data: transaction.toJson(),
      );

      return TransactionDto.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  @override
  Future<void> deleteTransaction(String id) async {
    try {
      await _dio.delete(ApiEndpoints.transaction(id));
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  @override
  Future<List<TransactionDto>> syncTransactions(
    List<TransactionDto> transactions,
  ) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.syncTransactions,
        data: {'transactions': transactions.map((t) => t.toJson()).toList()},
      );

      final data = response.data as Map<String, dynamic>;
      final synced = (data['synced'] as List<dynamic>?) ?? [];

      return synced
          .map((e) => TransactionDto.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  @override
  Future<TransactionSummaryDto> getTransactionSummary({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (startDate != null) {
        queryParams['startDate'] = startDate.toIso8601String();
      }
      if (endDate != null) {
        queryParams['endDate'] = endDate.toIso8601String();
      }

      // Si no hay endpoint de summary, calcular localmente
      // Por ahora retornamos valores calculados del cliente
      final transactions = await getTransactions(
        filter: TransactionFilter(
          startDate: startDate,
          endDate: endDate,
        ),
      );

      double totalIncome = 0;
      double totalExpense = 0;
      final byCategory = <String, double>{};

      for (final t in transactions) {
        if (t.type == 'income') {
          totalIncome += t.amount;
        } else {
          totalExpense += t.amount;
        }
        byCategory[t.categoryId] = (byCategory[t.categoryId] ?? 0) + t.amount;
      }

      return TransactionSummaryDto(
        totalIncome: totalIncome,
        totalExpense: totalExpense,
        transactionCount: transactions.length,
        byCategory: byCategory,
      );
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  @override
  Future<TransactionDto> stopRecurrence(String id) async {
    try {
      final response = await _dio.post(ApiEndpoints.stopRecurrence(id));
      return TransactionDto.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Parsea lista de transacciones de la respuesta
  /// El campo 'type' viene incluido en cada objeto de la API
  List<TransactionDto> _parseTransactionList(dynamic data) {
    if (data == null) return [];

    List<dynamic> items;
    if (data is List) {
      items = data;
    } else if (data is Map) {
      items = (data['data'] as List<dynamic>?) ?? [];
    } else {
      return [];
    }

    return items.map((e) {
      final json = e as Map<String, dynamic>;
      return TransactionDto.fromJson(json);
    }).toList();
  }

  /// Maneja errores de Dio y los convierte en excepciones de dominio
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
          return ServerException(message: message, statusCode: 401);
        }
        if (statusCode == 404) {
          return NotFoundException(message);
        }
        if (statusCode == 422 || statusCode == 400) {
          return ValidationException(message);
        }

        return ServerException(message: message, statusCode: statusCode);

      default:
        return ServerException(
          message: e.message ?? 'Error desconocido',
        );
    }
  }
}
