import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../../../budgets/domain/entities/budget.dart';
import '../../data/datasources/recurring_pattern_local_datasource.dart';
import '../../data/repositories/recurring_pattern_repository_impl.dart';
import '../../domain/entities/recurring_pattern.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/repositories/recurring_pattern_repository.dart';
import '../../domain/usecases/detect_recurring_patterns.dart';
import '../../domain/usecases/dismiss_recurring_pattern.dart';
import '../../domain/usecases/toggle_recurring_pattern.dart';
import 'transaction_providers.dart';

// ═══════════════════════════════════════════════════════════════════
// Data Sources
// ═══════════════════════════════════════════════════════════════════

/// Provider para el data source local de patrones recurrentes
final recurringPatternLocalDataSourceProvider =
    Provider<RecurringPatternLocalDataSource>((ref) {
  return RecurringPatternLocalDataSourceImpl();
});

// ═══════════════════════════════════════════════════════════════════
// Repository
// ═══════════════════════════════════════════════════════════════════

/// Provider para el repositorio de patrones recurrentes
final recurringPatternRepositoryProvider =
    Provider<RecurringPatternRepository>((ref) {
  return RecurringPatternRepositoryImpl(
    localDataSource: ref.watch(recurringPatternLocalDataSourceProvider),
  );
});

// ═══════════════════════════════════════════════════════════════════
// Use Cases
// ═══════════════════════════════════════════════════════════════════

/// Provider para DetectRecurringPatterns use case
final detectRecurringPatternsUseCaseProvider =
    Provider<DetectRecurringPatterns>((ref) {
  return DetectRecurringPatterns(
    transactionRepository: ref.watch(transactionRepositoryProvider),
    patternRepository: ref.watch(recurringPatternRepositoryProvider),
  );
});

/// Provider para ToggleRecurringPattern use case
final toggleRecurringPatternUseCaseProvider =
    Provider<ToggleRecurringPattern>((ref) {
  return ToggleRecurringPattern(
    repository: ref.watch(recurringPatternRepositoryProvider),
  );
});

/// Provider para DismissRecurringPattern use case
final dismissRecurringPatternUseCaseProvider =
    Provider<DismissRecurringPattern>((ref) {
  return DismissRecurringPattern(
    repository: ref.watch(recurringPatternRepositoryProvider),
  );
});

// ═══════════════════════════════════════════════════════════════════
// State Providers
// ═══════════════════════════════════════════════════════════════════

/// Stream de patrones recurrentes activos
final recurringPatternsProvider =
    StreamProvider.autoDispose<Either<Failure, List<RecurringPattern>>>((ref) {
  final repository = ref.watch(recurringPatternRepositoryProvider);
  return repository.watchPatterns();
});

/// Suma mensual de gastos recurrentes activos
final monthlyRecurringExpenseProvider = Provider<double>((ref) {
  final patternsAsync = ref.watch(recurringPatternsProvider);

  return patternsAsync.maybeWhen(
    data: (result) => result.fold(
      (_) => 0.0,
      (patterns) {
        return patterns
            .where((p) => p.isActive && p.type == TransactionType.expense)
            .fold(0.0, (sum, p) => sum + p.monthlyEstimate);
      },
    ),
    orElse: () => 0.0,
  );
});

/// Suma mensual de ingresos recurrentes activos
final monthlyRecurringIncomeProvider = Provider<double>((ref) {
  final patternsAsync = ref.watch(recurringPatternsProvider);

  return patternsAsync.maybeWhen(
    data: (result) => result.fold(
      (_) => 0.0,
      (patterns) {
        return patterns
            .where((p) => p.isActive && p.type == TransactionType.income)
            .fold(0.0, (sum, p) => sum + p.monthlyEstimate);
      },
    ),
    orElse: () => 0.0,
  );
});

/// Próximo patrón recurrente (más cercano a ejecutarse)
final nextRecurringProvider = Provider<RecurringPattern?>((ref) {
  final patternsAsync = ref.watch(recurringPatternsProvider);

  return patternsAsync.maybeWhen(
    data: (result) => result.fold(
      (_) => null,
      (patterns) {
        if (patterns.isEmpty) return null;

        final activePatterns =
            patterns.where((p) => p.isActive && p.daysUntilNext >= 0).toList();

        if (activePatterns.isEmpty) return null;

        // Ya viene ordenado por fecha, el primero es el más cercano
        return activePatterns.first;
      },
    ),
    orElse: () => null,
  );
});

/// Impacto de gastos recurrentes en un presupuesto específico
/// Retorna el porcentaje del presupuesto que será consumido por recurrentes
final budgetRecurringImpactProvider =
    Provider.family<double, Budget>((ref, budget) {
  final patternsAsync = ref.watch(recurringPatternsProvider);

  return patternsAsync.maybeWhen(
    data: (result) => result.fold(
      (_) => 0.0,
      (patterns) {
        // Filtrar patterns que aplican a este budget:
        // - Activos
        // - Tipo gasto
        // - Misma categoría (si el budget tiene categoryId)
        final applicablePatterns = patterns.where((p) {
          if (!p.isActive) return false;
          if (p.type != TransactionType.expense) return false;
          if (budget.categoryId != null &&
              p.categoryId != budget.categoryId) {
            return false;
          }
          return true;
        });

        if (applicablePatterns.isEmpty) return 0.0;

        // Sumar estimaciones mensuales
        final totalRecurring =
            applicablePatterns.fold(0.0, (sum, p) => sum + p.monthlyEstimate);

        // Calcular porcentaje del límite del presupuesto
        if (budget.limit <= 0) return 0.0;
        return totalRecurring / budget.limit;
      },
    ),
    orElse: () => 0.0,
  );
});

// ═══════════════════════════════════════════════════════════════════
// Notifier para operaciones
// ═══════════════════════════════════════════════════════════════════

/// Estado del notifier de patrones recurrentes
class RecurringPatternState {
  final bool isLoading;
  final bool isDetecting;
  final String? errorMessage;
  final int? lastDetectedCount;

  const RecurringPatternState({
    this.isLoading = false,
    this.isDetecting = false,
    this.errorMessage,
    this.lastDetectedCount,
  });

  RecurringPatternState copyWith({
    bool? isLoading,
    bool? isDetecting,
    String? errorMessage,
    int? lastDetectedCount,
  }) {
    return RecurringPatternState(
      isLoading: isLoading ?? this.isLoading,
      isDetecting: isDetecting ?? this.isDetecting,
      errorMessage: errorMessage,
      lastDetectedCount: lastDetectedCount ?? this.lastDetectedCount,
    );
  }
}

/// Notifier para manejar operaciones de patrones recurrentes
class RecurringPatternNotifier extends StateNotifier<RecurringPatternState> {
  final DetectRecurringPatterns _detectRecurringPatterns;
  final ToggleRecurringPattern _toggleRecurringPattern;
  final DismissRecurringPattern _dismissRecurringPattern;
  final Ref _ref;

  RecurringPatternNotifier({
    required DetectRecurringPatterns detectRecurringPatterns,
    required ToggleRecurringPattern toggleRecurringPattern,
    required DismissRecurringPattern dismissRecurringPattern,
    required Ref ref,
  })  : _detectRecurringPatterns = detectRecurringPatterns,
        _toggleRecurringPattern = toggleRecurringPattern,
        _dismissRecurringPattern = dismissRecurringPattern,
        _ref = ref,
        super(const RecurringPatternState());

  /// Ejecuta la detección de patrones recurrentes
  Future<void> detect() async {
    state = state.copyWith(isDetecting: true, errorMessage: null);

    final result = await _detectRecurringPatterns();

    result.fold(
      (failure) {
        state = state.copyWith(
          isDetecting: false,
          errorMessage: failure.message,
        );
      },
      (patterns) {
        state = state.copyWith(
          isDetecting: false,
          lastDetectedCount: patterns.length,
        );
        // Invalidate para refrescar el stream
        _ref.invalidate(recurringPatternsProvider);
      },
    );
  }

  /// Toggle activo/inactivo de un patrón
  Future<void> toggle(String patternId) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    final result = await _toggleRecurringPattern(patternId);

    result.fold(
      (failure) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: failure.message,
        );
      },
      (_) {
        state = state.copyWith(isLoading: false);
        _ref.invalidate(recurringPatternsProvider);
      },
    );
  }

  /// Descarta un patrón (no se mostrará más)
  Future<void> dismiss(String patternId) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    final result = await _dismissRecurringPattern(patternId);

    result.fold(
      (failure) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: failure.message,
        );
      },
      (_) {
        state = state.copyWith(isLoading: false);
        _ref.invalidate(recurringPatternsProvider);
      },
    );
  }
}

/// Provider para el notifier de patrones recurrentes
final recurringPatternNotifierProvider =
    StateNotifierProvider<RecurringPatternNotifier, RecurringPatternState>(
        (ref) {
  return RecurringPatternNotifier(
    detectRecurringPatterns: ref.watch(detectRecurringPatternsUseCaseProvider),
    toggleRecurringPattern: ref.watch(toggleRecurringPatternUseCaseProvider),
    dismissRecurringPattern: ref.watch(dismissRecurringPatternUseCaseProvider),
    ref: ref,
  );
});

// ═══════════════════════════════════════════════════════════════════
// DEBUG: Función de prueba para validación técnica del algoritmo
// ═══════════════════════════════════════════════════════════════════

/// Función pública de prueba para ejecutar y verificar el algoritmo de detección
/// 
/// Uso desde cualquier widget o desde debug console:
/// ```dart
/// await debugRunRecurringDetection(ref);
/// ```
Future<void> debugRunRecurringDetection(WidgetRef ref) async {
  debugPrint('');
  debugPrint('╔══════════════════════════════════════════════════════════════╗');
  debugPrint('║       DEBUG: Running Recurring Pattern Detection            ║');
  debugPrint('╚══════════════════════════════════════════════════════════════╝');
  debugPrint('');

  // Ejecutar el use case
  final detectUseCase = ref.read(detectRecurringPatternsUseCaseProvider);
  final result = await detectUseCase();

  result.fold(
    (failure) {
      debugPrint('');
      debugPrint('[DEBUG] ❌ DETECTION FAILED: ${failure.message}');
      debugPrint('');
    },
    (patterns) {
      debugPrint('');
      debugPrint('╔══════════════════════════════════════════════════════════════╗');
      debugPrint('║                    DETECTION RESULTS                         ║');
      debugPrint('╚══════════════════════════════════════════════════════════════╝');
      debugPrint('');
      debugPrint('[DEBUG] Total patterns detected: ${patterns.length}');
      debugPrint('');

      if (patterns.isEmpty) {
        debugPrint('[DEBUG] No recurring patterns found in the last 90 days.');
      } else {
        for (var i = 0; i < patterns.length; i++) {
          final p = patterns[i];
          debugPrint('[DEBUG] Pattern #${i + 1}:');
          debugPrint('  id: ${p.id}');
          debugPrint('  estimatedName: ${p.estimatedName}');
          debugPrint('  categoryId: ${p.categoryId}');
          debugPrint('  type: ${p.type.name}');
          debugPrint('  averageAmount: ${p.averageAmount.toStringAsFixed(2)}');
          debugPrint('  detectedFrequency: ${p.detectedFrequency.name}');
          debugPrint('  occurrenceCount: ${p.occurrenceCount}');
          debugPrint('  monthlyEstimate: ${p.monthlyEstimate.toStringAsFixed(2)}');
          debugPrint('  isActive: ${p.isActive}');
          debugPrint('  daysUntilNext: ${p.daysUntilNext}');
          debugPrint('');
        }
      }

      // Calcular totales
      final expensePatterns = patterns.where((p) => p.isActive && p.type == TransactionType.expense);
      final incomePatterns = patterns.where((p) => p.isActive && p.type == TransactionType.income);

      final totalMonthlyExpense = expensePatterns.fold(0.0, (sum, p) => sum + p.monthlyEstimate);
      final totalMonthlyIncome = incomePatterns.fold(0.0, (sum, p) => sum + p.monthlyEstimate);

      debugPrint('╔══════════════════════════════════════════════════════════════╗');
      debugPrint('║                    MONTHLY SUMMARY                           ║');
      debugPrint('╚══════════════════════════════════════════════════════════════╝');
      debugPrint('');
      debugPrint('[DEBUG] monthlyRecurringExpense: ${totalMonthlyExpense.toStringAsFixed(2)}');
      debugPrint('[DEBUG] monthlyRecurringIncome: ${totalMonthlyIncome.toStringAsFixed(2)}');
      debugPrint('[DEBUG] Net monthly recurring: ${(totalMonthlyIncome - totalMonthlyExpense).toStringAsFixed(2)}');
      debugPrint('');
      debugPrint('════════════════════════════════════════════════════════════════');
      debugPrint('');
    },
  );

  // Invalidar para refrescar providers
  ref.invalidate(recurringPatternsProvider);
}
