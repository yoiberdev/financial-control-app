import '../../domain/entities/transaction.dart';
import '../models/transaction_dto.dart';
import '../models/transaction_hive_model.dart';

/// Mapper para conversiones entre capas de Transaction
abstract class TransactionMapper {
  // ═══════════════════════════════════════════════════════════════════
  // DTO ↔ Entity
  // ═══════════════════════════════════════════════════════════════════

  /// Convierte DTO a Entity
  static Transaction fromDto(TransactionDto dto) => dto.toEntity();

  /// Convierte Entity a DTO
  static TransactionDto toDto(Transaction entity) =>
      TransactionDto.fromEntity(entity);

  /// Convierte lista de DTOs a Entities
  static List<Transaction> fromDtoList(List<TransactionDto> dtos) =>
      dtos.map((dto) => dto.toEntity()).toList();

  /// Convierte lista de Entities a DTOs
  static List<TransactionDto> toDtoList(List<Transaction> entities) =>
      entities.map((e) => TransactionDto.fromEntity(e)).toList();

  // ═══════════════════════════════════════════════════════════════════
  // HiveModel ↔ Entity
  // ═══════════════════════════════════════════════════════════════════

  /// Convierte HiveModel a Entity
  static Transaction fromHiveModel(TransactionHiveModel model) =>
      model.toEntity();

  /// Convierte Entity a HiveModel
  static TransactionHiveModel toHiveModel(Transaction entity) =>
      TransactionHiveModel.fromEntity(entity);

  /// Convierte lista de HiveModels a Entities
  static List<Transaction> fromHiveModelList(List<TransactionHiveModel> models) =>
      models.map((model) => model.toEntity()).toList();

  /// Convierte lista de Entities a HiveModels
  static List<TransactionHiveModel> toHiveModelList(List<Transaction> entities) =>
      entities.map((e) => TransactionHiveModel.fromEntity(e)).toList();

  // ═══════════════════════════════════════════════════════════════════
  // DTO ↔ HiveModel (para sincronización directa)
  // ═══════════════════════════════════════════════════════════════════

  /// Convierte DTO directamente a HiveModel
  static TransactionHiveModel dtoToHiveModel(TransactionDto dto) =>
      toHiveModel(fromDto(dto));

  /// Convierte HiveModel directamente a DTO
  static TransactionDto hiveModelToDto(TransactionHiveModel model) =>
      toDto(fromHiveModel(model));

  // ═══════════════════════════════════════════════════════════════════
  // Summary mapping
  // ═══════════════════════════════════════════════════════════════════

  /// Convierte TransactionSummaryDto a TransactionSummary
  static TransactionSummary summaryFromDto(TransactionSummaryDto dto) {
    return TransactionSummary(
      totalIncome: dto.totalIncome,
      totalExpense: dto.totalExpense,
      transactionCount: dto.transactionCount,
      byCategory: dto.byCategory,
    );
  }

  /// Calcula resumen desde lista de transacciones
  static TransactionSummary calculateSummary(List<Transaction> transactions) {
    double totalIncome = 0;
    double totalExpense = 0;
    final Map<String, double> byCategory = {};

    for (final t in transactions) {
      if (t.isDeleted) continue;

      if (t.type.isIncome) {
        totalIncome += t.amount;
      } else {
        totalExpense += t.amount;
      }

      byCategory[t.categoryId] = (byCategory[t.categoryId] ?? 0) + t.amount;
    }

    return TransactionSummary(
      totalIncome: totalIncome,
      totalExpense: totalExpense,
      transactionCount: transactions.where((t) => !t.isDeleted).length,
      byCategory: byCategory,
    );
  }
}
