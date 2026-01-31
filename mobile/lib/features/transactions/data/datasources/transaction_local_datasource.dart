import 'dart:async';

import 'package:hive/hive.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/storage/hive/hive_boxes.dart';
import '../../domain/entities/transaction.dart';
import '../mappers/transaction_mapper.dart';
import '../models/transaction_hive_model.dart';

/// Data source local para transacciones (Hive)
abstract class TransactionLocalDataSource {
  /// Obtiene todas las transacciones locales
  Future<List<Transaction>> getTransactions({
    TransactionFilter filter = TransactionFilter.empty,
    int? limit,
    int? offset,
  });

  /// Obtiene una transacción por ID
  Future<Transaction?> getTransactionById(String id);

  /// Guarda una transacción
  Future<Transaction> saveTransaction(Transaction transaction);

  /// Guarda múltiples transacciones
  Future<void> saveTransactions(List<Transaction> transactions);

  /// Elimina una transacción (hard delete)
  Future<void> deleteTransaction(String id);

  /// Obtiene transacciones no sincronizadas
  Future<List<Transaction>> getUnsyncedTransactions();

  /// Marca transacciones como sincronizadas
  Future<void> markAsSynced(List<String> ids);

  /// Stream de cambios en transacciones
  Stream<List<Transaction>> watchTransactions({
    TransactionFilter filter = TransactionFilter.empty,
  });

  /// Limpia todas las transacciones
  Future<void> clearAll();

  /// Obtiene el conteo de transacciones
  Future<int> getCount();
}

/// Implementación de TransactionLocalDataSource usando Hive
class TransactionLocalDataSourceImpl implements TransactionLocalDataSource {
  Box<TransactionHiveModel>? _box;
  Future<Box<TransactionHiveModel>>? _openFuture;

  Future<Box<TransactionHiveModel>> get _transactionsBox {
    if (_box != null && _box!.isOpen) return Future.value(_box!);

    // Evitar doble apertura concurrente
    return _openFuture ??= _openBox();
  }

  Future<Box<TransactionHiveModel>> _openBox() async {
    try {
      if (!Hive.isAdapterRegistered(HiveTypeIds.transaction)) {
        Hive.registerAdapter(TransactionHiveModelAdapter());
      }

      _box = await Hive.openBox<TransactionHiveModel>(HiveBoxes.transactions);
      return _box!;
    } finally {
      _openFuture = null;
    }
  }

  @override
  Future<List<Transaction>> getTransactions({
    TransactionFilter filter = TransactionFilter.empty,
    int? limit,
    int? offset,
  }) async {
    try {
      final box = await _transactionsBox;
      var transactions = box.values
          .map((model) => TransactionMapper.fromHiveModel(model))
          .where((t) => _matchesFilter(t, filter))
          .toList();

      // Ordenar por fecha descendente
      transactions.sort((a, b) => b.date.compareTo(a.date));

      // Aplicar paginación
      if (offset != null && offset > 0) {
        transactions = transactions.skip(offset).toList();
      }
      if (limit != null && limit > 0) {
        transactions = transactions.take(limit).toList();
      }

      return transactions;
    } catch (e) {
      throw CacheException('Error al obtener transacciones: $e');
    }
  }

  @override
  Future<Transaction?> getTransactionById(String id) async {
    try {
      final box = await _transactionsBox;
      final model = box.get(id);
      return model != null ? TransactionMapper.fromHiveModel(model) : null;
    } catch (e) {
      throw CacheException('Error al obtener transacción: $e');
    }
  }

  @override
  Future<Transaction> saveTransaction(Transaction transaction) async {
    try {
      final box = await _transactionsBox;
      final model = TransactionMapper.toHiveModel(transaction);
      await box.put(transaction.id, model);
      return transaction;
    } catch (e) {
      throw CacheException('Error al guardar transacción: $e');
    }
  }

  @override
  Future<void> saveTransactions(List<Transaction> transactions) async {
    try {
      final box = await _transactionsBox;
      final models = <String, TransactionHiveModel>{};
      for (final t in transactions) {
        models[t.id] = TransactionMapper.toHiveModel(t);
      }
      await box.putAll(models);
    } catch (e) {
      throw CacheException('Error al guardar transacciones: $e');
    }
  }

  @override
  Future<void> deleteTransaction(String id) async {
    try {
      final box = await _transactionsBox;
      await box.delete(id);
    } catch (e) {
      throw CacheException('Error al eliminar transacción: $e');
    }
  }

  @override
  Future<List<Transaction>> getUnsyncedTransactions() async {
    try {
      final box = await _transactionsBox;
      return box.values
          .map((model) => TransactionMapper.fromHiveModel(model))
          .where((t) => !t.isSynced)
          .toList();
    } catch (e) {
      throw CacheException('Error al obtener transacciones no sincronizadas: $e');
    }
  }

  @override
  Future<void> markAsSynced(List<String> ids) async {
    try {
      final box = await _transactionsBox;
      for (final id in ids) {
        final model = box.get(id);
        if (model != null) {
          final entity = TransactionMapper.fromHiveModel(model);
          final updated = entity.markAsSynced();
          await box.put(id, TransactionMapper.toHiveModel(updated));
        }
      }
    } catch (e) {
      throw CacheException('Error al marcar transacciones: $e');
    }
  }

  @override
  Stream<List<Transaction>> watchTransactions({
    TransactionFilter filter = TransactionFilter.empty,
  }) async* {
    final box = await _transactionsBox;

    // Emitir estado inicial
    yield box.values
        .map((model) => TransactionMapper.fromHiveModel(model))
        .where((t) => _matchesFilter(t, filter))
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    // Escuchar cambios
    yield* box.watch().map((_) {
      final transactions = box.values
          .map((model) => TransactionMapper.fromHiveModel(model))
          .where((t) => _matchesFilter(t, filter))
          .toList()
        ..sort((a, b) => b.date.compareTo(a.date));
      return transactions;
    });
  }

  @override
  Future<void> clearAll() async {
    try {
      final box = await _transactionsBox;
      await box.clear();
    } catch (e) {
      throw CacheException('Error al limpiar transacciones: $e');
    }
  }

  @override
  Future<int> getCount() async {
    try {
      final box = await _transactionsBox;
      return box.length;
    } catch (e) {
      throw CacheException('Error al contar transacciones: $e');
    }
  }

  /// Verifica si una transacción coincide con el filtro
  bool _matchesFilter(Transaction t, TransactionFilter filter) {
    // Excluir eliminados a menos que se especifique
    if (!filter.includeDeleted && t.isDeleted) return false;

    // Filtrar por tipo
    if (filter.type != null && t.type != filter.type) return false;

    // Filtrar por categoría
    if (filter.categoryId != null && t.categoryId != filter.categoryId) {
      return false;
    }

    // Filtrar por rango de fechas
    if (filter.startDate != null && t.date.isBefore(filter.startDate!)) {
      return false;
    }
    if (filter.endDate != null && t.date.isAfter(filter.endDate!)) {
      return false;
    }

    // Filtrar por monto
    if (filter.minAmount != null && t.amount < filter.minAmount!) return false;
    if (filter.maxAmount != null && t.amount > filter.maxAmount!) return false;

    // Filtrar por recurrencia
    if (filter.isRecurring != null && t.isRecurring != filter.isRecurring) {
      return false;
    }

    // Filtrar por tags
    if (filter.tags != null && filter.tags!.isNotEmpty) {
      if (!filter.tags!.any((tag) => t.tags.contains(tag))) return false;
    }

    // Filtrar por búsqueda de texto
    if (filter.searchQuery != null && filter.searchQuery!.isNotEmpty) {
      final query = filter.searchQuery!.toLowerCase();
      if (!t.description.toLowerCase().contains(query) &&
          !(t.notes?.toLowerCase().contains(query) ?? false)) {
        return false;
      }
    }

    return true;
  }
}
