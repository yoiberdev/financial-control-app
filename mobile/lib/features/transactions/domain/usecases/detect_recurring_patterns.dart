import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/errors/failures.dart';
import '../entities/recurring_pattern.dart';
import '../entities/transaction.dart';
import '../repositories/recurring_pattern_repository.dart';
import '../repositories/transaction_repository.dart';

/// Use case para detectar patrones recurrentes en las transacciones
/// Algoritmo:
/// 1. Fetch transacciones últimos 90 días (no deleted, no child)
/// 2. Agrupar por (categoryId, type)
/// 3. Por grupo, clusterizar por monto similar (±5%)
/// 4. Por cluster con ≥2 items, detectar intervalos regulares
/// 5. Merge con patterns existentes
class DetectRecurringPatterns {
  final TransactionRepository _transactionRepository;
  final RecurringPatternRepository _patternRepository;
  final Uuid _uuid;

  DetectRecurringPatterns({
    required TransactionRepository transactionRepository,
    required RecurringPatternRepository patternRepository,
    Uuid? uuid,
  })  : _transactionRepository = transactionRepository,
        _patternRepository = patternRepository,
        _uuid = uuid ?? const Uuid();

  Future<Either<Failure, List<RecurringPattern>>> call() async {
    // 1. Obtener transacciones de los últimos 90 días
    final now = DateTime.now();
    final startDate = now.subtract(const Duration(days: 90));

    final filter = TransactionFilter(
      startDate: startDate,
      endDate: now,
    );

    final transactionsResult = await _transactionRepository.getTransactions(
      filter: filter,
    );

    return transactionsResult.fold(
      (failure) => Left(failure),
      (transactions) async {
        // Filtrar: no deleted, no child
        final filtered = transactions
            .where((t) => !t.isDeleted && !t.isChildTransaction)
            .toList();

        debugPrint('[RecurringDetection] ════════════════════════════════════');
        debugPrint('[RecurringDetection] Starting detection...');
        debugPrint('[RecurringDetection] Total transactions fetched: ${transactions.length}');
        debugPrint('[RecurringDetection] After filtering (no deleted, no child): ${filtered.length}');

        if (filtered.isEmpty) {
          debugPrint('[RecurringDetection] No transactions to analyze. Exiting.');
          return const Right([]);
        }

        // 2. Agrupar por (categoryId, type)
        final groups = _groupByCategoryAndType(filtered);
        debugPrint('[RecurringDetection] Groups by (categoryId, type): ${groups.length}');
        for (final entry in groups.entries) {
          debugPrint('[RecurringDetection]   ${entry.key}: ${entry.value.length} transactions');
        }

        // 3. Por cada grupo, clusterizar por monto similar
        final detectedPatterns = <RecurringPattern>[];

        for (final group in groups.values) {
          final clusters = _clusterByAmount(group);

          // 4. Por cada cluster con ≥2 items, detectar patrones
          for (final cluster in clusters) {
            if (cluster.length < 2) continue;

            final pattern = _detectPatternInCluster(cluster);
            if (pattern != null) {
              detectedPatterns.add(pattern);
            }
          }
        }

        // 5. Merge con patterns existentes
        final existingResult = await _patternRepository.getPatterns(
          includeInactive: true,
          includeDismissed: true,
        );

        return existingResult.fold(
          (failure) => Left(failure),
          (existingPatterns) async {
            final mergedPatterns =
                _mergePatterns(detectedPatterns, existingPatterns);

            // Guardar patterns actualizados
            final saveResult =
                await _patternRepository.savePatterns(mergedPatterns);

            return saveResult.fold(
              (failure) => Left(failure),
              (saved) {
                final activePatterns = saved.where((p) => !p.isDismissed).toList();
                debugPrint('[RecurringDetection] ════════════════════════════════════');
                debugPrint('[RecurringDetection] Detection complete!');
                debugPrint('[RecurringDetection] Total patterns saved: ${saved.length}');
                debugPrint('[RecurringDetection] Active patterns (not dismissed): ${activePatterns.length}');
                return Right(activePatterns);
              },
            );
          },
        );
      },
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // Helpers privados
  // ═══════════════════════════════════════════════════════════════

  /// Agrupa transacciones por categoryId y type
  Map<String, List<Transaction>> _groupByCategoryAndType(
      List<Transaction> transactions) {
    final groups = <String, List<Transaction>>{};

    for (final t in transactions) {
      final key = '${t.categoryId}_${t.type.name}';
      groups.putIfAbsent(key, () => []).add(t);
    }

    return groups;
  }

  /// Clusteriza transacciones por monto similar (±5%)
  List<List<Transaction>> _clusterByAmount(List<Transaction> transactions) {
    if (transactions.isEmpty) return [];

    // Ordenar por monto
    final sorted = List<Transaction>.from(transactions)
      ..sort((a, b) => a.amount.compareTo(b.amount));

    final clusters = <List<Transaction>>[];
    var currentCluster = <Transaction>[sorted.first];

    for (var i = 1; i < sorted.length; i++) {
      final current = sorted[i];
      final pivot = currentCluster.first.amount;

      // Si diferencia ≤5% del pivot, agregar al cluster
      if ((current.amount - pivot).abs() <= pivot * 0.05) {
        currentCluster.add(current);
      } else {
        // Nuevo cluster
        clusters.add(currentCluster);
        currentCluster = [current];
      }
    }

    clusters.add(currentCluster);
    return clusters;
  }

  /// Detecta patrón recurrente en un cluster de transacciones
  RecurringPattern? _detectPatternInCluster(List<Transaction> cluster) {
    if (cluster.length < 2) return null;

    // Ordenar por fecha
    final sorted = List<Transaction>.from(cluster)
      ..sort((a, b) => a.date.compareTo(b.date));

    // Calcular intervalos entre transacciones consecutivas
    final intervals = <int>[];
    for (var i = 1; i < sorted.length; i++) {
      final diff = sorted[i].date.difference(sorted[i - 1].date).inDays;
      intervals.add(diff);
    }

    if (intervals.isEmpty) return null;

    // Calcular mediana de intervalos
    final sortedIntervals = List<int>.from(intervals)..sort();
    final median = sortedIntervals[sortedIntervals.length ~/ 2];

    // Detectar frecuencia según mediana
    final frequency = _detectFrequency(median);
    if (frequency == null) return null;

    // Verificar consistencia: >60% de intervalos dentro de ±30% del esperado
    final expectedDays = _getExpectedDays(frequency);
    var validCount = 0;
    for (final interval in intervals) {
      if ((interval - expectedDays).abs() <= expectedDays * 0.30) {
        validCount++;
      }
    }

    final consistencyRatio = validCount / intervals.length;
    if (consistencyRatio < 0.60) {
      debugPrint('[RecurringDetection] ❌ REJECTED cluster:');
      debugPrint('  categoryId: ${cluster.first.categoryId}');
      debugPrint('  type: ${cluster.first.type.name}');
      debugPrint('  occurrenceCount: ${cluster.length}');
      debugPrint('  intervals: $intervals');
      debugPrint('  median: $median days');
      debugPrint('  frequency: ${frequency.name}');
      debugPrint('  consistencyRatio: ${(consistencyRatio * 100).toStringAsFixed(1)}% (need 60%)');
      return null;
    }

    // Calcular estadísticas del monto
    final amounts = cluster.map((t) => t.amount).toList();
    final avgAmount = amounts.reduce((a, b) => a + b) / amounts.length;
    final minAmount = amounts.reduce((a, b) => a < b ? a : b);
    final maxAmount = amounts.reduce((a, b) => a > b ? a : b);

    // DEBUG: Log del cluster detectado exitosamente
    debugPrint('[RecurringDetection] ✅ DETECTED cluster:');
    debugPrint('  categoryId: ${cluster.first.categoryId}');
    debugPrint('  type: ${cluster.first.type.name}');
    debugPrint('  averageAmount: ${avgAmount.toStringAsFixed(2)}');
    debugPrint('  detectedFrequency: ${frequency.name}');
    debugPrint('  occurrenceCount: ${cluster.length}');
    debugPrint('  intervals: $intervals');
    debugPrint('  consistencyRatio: ${(consistencyRatio * 100).toStringAsFixed(1)}%');

    // Calcular próxima fecha estimada
    final lastTransaction = sorted.last;
    final nextDate = lastTransaction.date.add(Duration(days: expectedDays));

    final now = DateTime.now();

    return RecurringPattern(
      id: _uuid.v4(),
      estimatedName: cluster.first.description.isNotEmpty
          ? cluster.first.description
          : 'Pago recurrente',
      categoryId: cluster.first.categoryId,
      type: cluster.first.type,
      averageAmount: avgAmount,
      minAmount: minAmount,
      maxAmount: maxAmount,
      detectedFrequency: frequency,
      lastOccurrence: lastTransaction.date,
      nextEstimatedDate: nextDate,
      occurrenceCount: cluster.length,
      transactionIds: cluster.map((t) => t.id).toList(),
      isActive: true,
      isDismissed: false,
      createdAt: now,
      updatedAt: now,
    );
  }

  /// Detecta frecuencia según días de intervalo
  RecurrenceFrequency? _detectFrequency(int days) {
    if (days <= 2) return RecurrenceFrequency.daily;
    if (days >= 5 && days <= 9) return RecurrenceFrequency.weekly;
    if (days >= 12 && days <= 16) return RecurrenceFrequency.biweekly;
    if (days >= 25 && days <= 35) return RecurrenceFrequency.monthly;
    if (days >= 350 && days <= 380) return RecurrenceFrequency.yearly;
    return null;
  }

  /// Obtiene días esperados según frecuencia
  int _getExpectedDays(RecurrenceFrequency frequency) {
    switch (frequency) {
      case RecurrenceFrequency.daily:
        return 1;
      case RecurrenceFrequency.weekly:
        return 7;
      case RecurrenceFrequency.biweekly:
        return 14;
      case RecurrenceFrequency.monthly:
        return 30;
      case RecurrenceFrequency.yearly:
        return 365;
    }
  }

  /// Merge patterns nuevos con existentes
  List<RecurringPattern> _mergePatterns(
    List<RecurringPattern> detected,
    List<RecurringPattern> existing,
  ) {
    final result = <RecurringPattern>[];
    final matchedExistingIds = <String>{};

    for (final newPattern in detected) {
      // Buscar match en existentes
      RecurringPattern? match;
      for (final existing in existing) {
        if (_patternsMatch(newPattern, existing)) {
          match = existing;
          matchedExistingIds.add(existing.id);
          break;
        }
      }

      if (match != null) {
        // Actualizar datos pero preservar isActive/isDismissed
        result.add(newPattern.copyWith(
          id: match.id,
          isActive: match.isActive,
          isDismissed: match.isDismissed,
          createdAt: match.createdAt,
        ));
      } else {
        // Nuevo pattern
        result.add(newPattern);
      }
    }

    // Mantener patterns existentes que no fueron matcheados
    for (final existing in existing) {
      if (!matchedExistingIds.contains(existing.id)) {
        result.add(existing);
      }
    }

    return result;
  }

  /// Verifica si dos patterns son el mismo (match)
  bool _patternsMatch(RecurringPattern a, RecurringPattern b) {
    if (a.categoryId != b.categoryId) return false;
    if (a.type != b.type) return false;
    if (a.detectedFrequency != b.detectedFrequency) return false;

    // Monto cercano (±10%)
    final avgDiff = (a.averageAmount - b.averageAmount).abs();
    final avgPercent = avgDiff / b.averageAmount;
    return avgPercent <= 0.10;
  }
}
