# Arquitectura Flutter + Riverpod (Offline-First)

## Principios de Arquitectura

```
┌────────────────────────────────────────────────────────────────────┐
│                         PRINCIPIOS                                 │
├────────────────────────────────────────────────────────────────────┤
│  1. OFFLINE-FIRST    → Local DB es fuente primaria               │
│  2. CLEAN LAYERS     → Data → Domain → Presentation              │
│  3. SINGLE TRUTH     → Transaction unifica gastos/ingresos       │
│  4. FAIL GRACEFULLY  → Either<Failure, Data> siempre             │
│  5. NO LOGIC IN REPO → UseCases contienen reglas de negocio      │
└────────────────────────────────────────────────────────────────────┘
```

---

## Visión General

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                            PRESENTATION                                     │
│  ┌─────────┐ ┌─────────┐ ┌─────────┐ ┌─────────┐ ┌─────────┐               │
│  │  Home   │ │ Trans-  │ │  Goals  │ │ Budgets │ │Settings │               │
│  │ Screen  │ │ actions │ │ Screen  │ │ Screen  │ │ Screen  │               │
│  └────┬────┘ └────┬────┘ └────┬────┘ └────┬────┘ └────┬────┘               │
│       └───────────┴──────┬────┴───────────┴───────────┘                    │
│                          ▼                                                  │
│               ┌─────────────────────┐                                       │
│               │   RIVERPOD STATE    │                                       │
│               │    (Providers)      │                                       │
│               └──────────┬──────────┘                                       │
├──────────────────────────┼──────────────────────────────────────────────────┤
│                          │              DOMAIN                              │
│               ┌──────────▼──────────┐                                       │
│               │      USE CASES      │  ◄── Lógica de negocio aquí          │
│               │  GetTransactions    │                                       │
│               │  CreateTransaction  │                                       │
│               │  GetHomeSummary     │                                       │
│               └──────────┬──────────┘                                       │
│                          │                                                  │
│               ┌──────────▼──────────┐                                       │
│               │      ENTITIES       │  ◄── Objetos puros, sin dependencias │
│               │    Transaction      │                                       │
│               │    Goal, Budget     │                                       │
│               └──────────┬──────────┘                                       │
│                          │                                                  │
│               ┌──────────▼──────────┐                                       │
│               │ REPOSITORY ABSTRACT │  ◄── Contratos (interfaces)          │
│               └──────────┬──────────┘                                       │
├──────────────────────────┼──────────────────────────────────────────────────┤
│                          │              DATA                                │
│               ┌──────────▼──────────┐                                       │
│               │  REPOSITORY IMPL    │  ◄── Decide: local vs remote         │
│               └──────────┬──────────┘                                       │
│                          │                                                  │
│         ┌────────────────┼────────────────┐                                 │
│         ▼                ▼                ▼                                 │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐                         │
│  │   REMOTE    │  │    LOCAL    │  │   MAPPERS   │                         │
│  │ DataSource  │  │  DataSource │  │ DTO↔Entity  │                         │
│  │   (API)     │  │   (Hive)    │  │             │                         │
│  └─────────────┘  └─────────────┘  └─────────────┘                         │
│         │                │                                                  │
│         ▼                ▼                                                  │
│  ┌─────────────┐  ┌─────────────┐                                          │
│  │  API Client │  │  Hive Boxes │                                          │
│  │    (Dio)    │  │  (Storage)  │                                          │
│  └─────────────┘  └─────────────┘                                          │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

## 1. Estructura de Carpetas Completa

```
lib/
├── main.dart
├── app.dart
│
├── core/                              # ════════════════════════════════
│   │                                  # INFRAESTRUCTURA GLOBAL
│   │                                  # ════════════════════════════════
│   │
│   ├── api/                           # Cliente HTTP
│   │   ├── api_client.dart            # Dio configurado
│   │   ├── api_endpoints.dart         # URLs
│   │   └── api_interceptors.dart      # Auth, retry, logging
│   │
│   ├── storage/                       # 🆕 Persistencia local
│   │   ├── hive/
│   │   │   ├── hive_init.dart         # Inicialización y adapters
│   │   │   ├── hive_boxes.dart        # Box names constants
│   │   │   └── adapters/
│   │   │       ├── transaction_adapter.dart
│   │   │       ├── goal_adapter.dart
│   │   │       ├── budget_adapter.dart
│   │   │       └── category_adapter.dart
│   │   │
│   │   ├── local_storage.dart         # Interface abstracta
│   │   └── sync/
│   │       ├── sync_manager.dart      # Sincronización local↔remote
│   │       └── sync_status.dart       # Estado de sync
│   │
│   ├── errors/                        # 🆕 Manejo de errores global
│   │   ├── failures.dart              # Failure classes
│   │   ├── exceptions.dart            # Exception classes
│   │   └── either.dart                # Either<Failure, T> helpers
│   │
│   ├── network/                       # 🆕 Conectividad
│   │   ├── network_info.dart          # Check online/offline
│   │   └── connectivity_provider.dart
│   │
│   ├── theme/
│   │   ├── app_theme.dart
│   │   ├── app_colors.dart
│   │   ├── app_typography.dart
│   │   └── app_spacing.dart
│   │
│   ├── router/
│   │   ├── app_router.dart
│   │   └── routes.dart
│   │
│   ├── utils/
│   │   ├── currency_formatter.dart
│   │   ├── date_formatter.dart
│   │   └── extensions/
│   │       ├── context_x.dart
│   │       ├── datetime_x.dart
│   │       └── either_x.dart
│   │
│   └── providers/                     # Providers de infraestructura
│       ├── dio_provider.dart
│       ├── hive_provider.dart
│       └── connectivity_provider.dart
│
├── shared/                            # ════════════════════════════════
│   │                                  # WIDGETS REUTILIZABLES
│   │                                  # ════════════════════════════════
│   │
│   ├── widgets/
│   │   ├── cards/
│   │   │   ├── balance_card.dart
│   │   │   ├── summary_card.dart
│   │   │   ├── goal_card.dart
│   │   │   └── transaction_item.dart
│   │   │
│   │   ├── inputs/
│   │   │   ├── amount_input.dart
│   │   │   ├── category_selector.dart
│   │   │   └── date_picker_field.dart
│   │   │
│   │   ├── feedback/
│   │   │   ├── loading_overlay.dart
│   │   │   ├── empty_state.dart
│   │   │   ├── error_state.dart
│   │   │   ├── skeleton_loader.dart
│   │   │   └── offline_banner.dart    # 🆕 Indicador offline
│   │   │
│   │   ├── layout/
│   │   │   ├── main_shell.dart
│   │   │   ├── section_header.dart
│   │   │   └── bottom_sheet_container.dart
│   │   │
│   │   └── charts/
│   │       ├── progress_bar.dart
│   │       ├── pie_chart_widget.dart
│   │       └── trend_indicator.dart
│   │
│   └── dialogs/
│       ├── confirm_dialog.dart
│       └── date_range_picker.dart
│
└── features/                          # ════════════════════════════════
    │                                  # FEATURES POR DOMINIO
    │                                  # ════════════════════════════════
    │
    ├── transactions/                  # ══════════════════════════════
    │   │                              # FEATURE PRINCIPAL (60% de la app)
    │   │                              # ══════════════════════════════
    │   │
    │   ├── data/
    │   │   ├── datasources/
    │   │   │   ├── transaction_remote_datasource.dart
    │   │   │   └── transaction_local_datasource.dart   # 🆕 Hive
    │   │   │
    │   │   ├── models/
    │   │   │   ├── transaction_dto.dart
    │   │   │   └── transaction_dto.g.dart
    │   │   │
    │   │   ├── mappers/                                # 🆕 Separado
    │   │   │   └── transaction_mapper.dart
    │   │   │
    │   │   └── repositories/
    │   │       └── transaction_repository_impl.dart
    │   │
    │   ├── domain/
    │   │   ├── entities/
    │   │   │   ├── transaction.dart
    │   │   │   └── transactions_summary.dart
    │   │   │
    │   │   ├── repositories/
    │   │   │   └── transaction_repository.dart         # Abstract
    │   │   │
    │   │   └── usecases/                               # 🆕 Separados
    │   │       ├── get_transactions.dart
    │   │       ├── get_transaction_by_id.dart
    │   │       ├── create_transaction.dart
    │   │       ├── delete_transaction.dart
    │   │       ├── get_transactions_summary.dart
    │   │       └── sync_transactions.dart
    │   │
    │   └── presentation/
    │       ├── providers/
    │       │   ├── transactions_provider.dart
    │       │   ├── transactions_filter_provider.dart
    │       │   └── transaction_form_provider.dart
    │       │
    │       ├── screens/
    │       │   ├── transactions_screen.dart
    │       │   └── transaction_detail_screen.dart
    │       │
    │       └── widgets/
    │           ├── transactions_list.dart
    │           ├── transaction_filters.dart
    │           ├── period_pills.dart
    │           └── quick_add_sheet.dart                # 🆕 Aquí, no feature separada
    │
    ├── home/                          # Solo agregaciones
    │   ├── domain/
    │   │   ├── entities/
    │   │   │   └── home_summary.dart
    │   │   └── usecases/
    │   │       └── get_home_summary.dart               # Usa TransactionRepository
    │   │
    │   └── presentation/
    │       ├── providers/
    │       │   └── home_provider.dart
    │       ├── screens/
    │       │   └── home_screen.dart
    │       └── widgets/
    │           ├── balance_hero.dart
    │           ├── summary_cards_row.dart
    │           ├── budget_progress_section.dart
    │           └── recent_transactions_section.dart
    │
    ├── goals/
    │   ├── data/
    │   │   ├── datasources/
    │   │   │   ├── goal_remote_datasource.dart
    │   │   │   └── goal_local_datasource.dart
    │   │   ├── models/
    │   │   │   └── goal_dto.dart
    │   │   ├── mappers/
    │   │   │   └── goal_mapper.dart
    │   │   └── repositories/
    │   │       └── goal_repository_impl.dart
    │   │
    │   ├── domain/
    │   │   ├── entities/
    │   │   │   └── goal.dart
    │   │   ├── repositories/
    │   │   │   └── goal_repository.dart
    │   │   └── usecases/
    │   │       ├── get_goals.dart
    │   │       ├── create_goal.dart
    │   │       ├── deposit_to_goal.dart
    │   │       └── withdraw_from_goal.dart
    │   │
    │   └── presentation/
    │       ├── providers/
    │       │   └── goals_provider.dart
    │       ├── screens/
    │       │   ├── goals_screen.dart
    │       │   └── goal_detail_screen.dart
    │       └── widgets/
    │           ├── goal_card_expanded.dart
    │           └── deposit_sheet.dart
    │
    ├── budgets/
    │   ├── data/
    │   │   ├── datasources/
    │   │   │   ├── budget_remote_datasource.dart
    │   │   │   └── budget_local_datasource.dart
    │   │   ├── models/
    │   │   │   └── budget_dto.dart
    │   │   ├── mappers/
    │   │   │   └── budget_mapper.dart
    │   │   └── repositories/
    │   │       └── budget_repository_impl.dart
    │   │
    │   ├── domain/
    │   │   ├── entities/
    │   │   │   ├── budget.dart
    │   │   │   └── budget_with_spending.dart
    │   │   ├── repositories/
    │   │   │   └── budget_repository.dart
    │   │   └── usecases/
    │   │       ├── get_budgets.dart
    │   │       ├── get_budgets_with_spending.dart
    │   │       └── create_budget.dart
    │   │
    │   └── presentation/
    │       ├── providers/
    │       │   └── budgets_provider.dart
    │       ├── screens/
    │       │   └── budgets_screen.dart
    │       └── widgets/
    │           └── budget_item.dart
    │
    ├── categories/
    │   ├── data/
    │   │   ├── datasources/
    │   │   │   ├── category_remote_datasource.dart
    │   │   │   └── category_local_datasource.dart
    │   │   ├── models/
    │   │   │   └── category_dto.dart
    │   │   ├── mappers/
    │   │   │   └── category_mapper.dart
    │   │   └── repositories/
    │   │       └── category_repository_impl.dart
    │   │
    │   ├── domain/
    │   │   ├── entities/
    │   │   │   └── category.dart
    │   │   ├── repositories/
    │   │   │   └── category_repository.dart
    │   │   └── usecases/
    │   │       ├── get_categories.dart
    │   │       └── create_category.dart
    │   │
    │   └── presentation/
    │       ├── providers/
    │       │   └── categories_provider.dart
    │       └── screens/
    │           └── categories_screen.dart
    │
    ├── recurring/
    │   ├── domain/
    │   │   ├── entities/
    │   │   │   └── recurring_summary.dart
    │   │   └── usecases/
    │   │       ├── get_recurring_transactions.dart
    │   │       └── stop_recurrence.dart
    │   │
    │   └── presentation/
    │       ├── providers/
    │       │   └── recurring_provider.dart
    │       ├── screens/
    │       │   └── recurring_screen.dart
    │       └── widgets/
    │           └── recurring_item.dart
    │
    ├── projections/
    │   ├── domain/
    │   │   ├── entities/
    │   │   │   ├── month_projection.dart
    │   │   │   └── projection_event.dart
    │   │   └── usecases/
    │   │       └── calculate_projections.dart
    │   │
    │   └── presentation/
    │       ├── providers/
    │       │   └── projections_provider.dart
    │       ├── screens/
    │       │   └── projections_screen.dart
    │       └── widgets/
    │           └── month_projection_card.dart
    │
    └── settings/
        └── presentation/
            ├── screens/
            │   └── settings_screen.dart
            └── widgets/
                └── settings_section.dart
```

---

## 2. Core: Error Handling Global

### Failures (Errores de dominio)

```dart
// lib/core/errors/failures.dart

import 'package:freezed_annotation/freezed_annotation.dart';

part 'failures.freezed.dart';

@freezed
sealed class Failure with _$Failure {
  /// Error de red (sin conexión, timeout)
  const factory Failure.network({
    @Default('Error de conexión') String message,
  }) = NetworkFailure;

  /// Error del servidor (500, 502, etc)
  const factory Failure.server({
    required String message,
    int? statusCode,
  }) = ServerFailure;

  /// Error de caché/storage local
  const factory Failure.cache({
    @Default('Error al acceder a datos locales') String message,
  }) = CacheFailure;

  /// Error de validación
  const factory Failure.validation({
    required String message,
    Map<String, String>? fieldErrors,
  }) = ValidationFailure;

  /// Recurso no encontrado
  const factory Failure.notFound({
    @Default('Recurso no encontrado') String message,
  }) = NotFoundFailure;

  /// Error desconocido
  const factory Failure.unexpected({
    @Default('Error inesperado') String message,
    Object? error,
  }) = UnexpectedFailure;
}

extension FailureX on Failure {
  String get displayMessage => when(
    network: (msg) => msg,
    server: (msg, _) => msg,
    cache: (msg) => msg,
    validation: (msg, _) => msg,
    notFound: (msg) => msg,
    unexpected: (msg, _) => msg,
  );

  bool get isNetworkError => this is NetworkFailure;
  bool get shouldRetry => isNetworkError || this is ServerFailure;
}
```

### Exceptions (Errores técnicos)

```dart
// lib/core/errors/exceptions.dart

/// Excepción de servidor
class ServerException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic response;

  const ServerException({
    required this.message,
    this.statusCode,
    this.response,
  });

  @override
  String toString() => 'ServerException: $message (code: $statusCode)';
}

/// Excepción de caché
class CacheException implements Exception {
  final String message;

  const CacheException([this.message = 'Error de caché']);

  @override
  String toString() => 'CacheException: $message';
}

/// Excepción de red
class NetworkException implements Exception {
  final String message;

  const NetworkException([this.message = 'Sin conexión a internet']);

  @override
  String toString() => 'NetworkException: $message';
}
```

### Either Helper

```dart
// lib/core/errors/either.dart

import 'package:fpdart/fpdart.dart';
import 'failures.dart';

/// Type alias para resultados
typedef Result<T> = Either<Failure, T>;

/// Extensiones útiles
extension ResultX<T> on Result<T> {
  /// Ejecuta callback si es éxito
  void onSuccess(void Function(T data) callback) {
    fold((_) {}, callback);
  }

  /// Ejecuta callback si es error
  void onFailure(void Function(Failure failure) callback) {
    fold(callback, (_) {});
  }

  /// Obtiene valor o lanza excepción
  T getOrThrow() {
    return fold(
      (failure) => throw Exception(failure.displayMessage),
      (data) => data,
    );
  }

  /// Obtiene valor o devuelve default
  T getOrElse(T defaultValue) {
    return fold((_) => defaultValue, (data) => data);
  }

  /// Convierte a AsyncValue para Riverpod
  AsyncValue<T> toAsyncValue() {
    return fold(
      (failure) => AsyncValue.error(failure, StackTrace.current),
      (data) => AsyncValue.data(data),
    );
  }
}

/// Helper para ejecutar código que puede fallar
Future<Result<T>> runCatching<T>(Future<T> Function() action) async {
  try {
    final result = await action();
    return Right(result);
  } on ServerException catch (e) {
    return Left(Failure.server(message: e.message, statusCode: e.statusCode));
  } on CacheException catch (e) {
    return Left(Failure.cache(message: e.message));
  } on NetworkException catch (e) {
    return Left(Failure.network(message: e.message));
  } catch (e) {
    return Left(Failure.unexpected(error: e));
  }
}
```

---

## 3. Core: Storage Local (Hive)

### Inicialización

```dart
// lib/core/storage/hive/hive_init.dart

import 'package:hive_flutter/hive_flutter.dart';
import 'hive_boxes.dart';
import 'adapters/transaction_adapter.dart';
import 'adapters/category_adapter.dart';
import 'adapters/goal_adapter.dart';
import 'adapters/budget_adapter.dart';

class HiveInit {
  static Future<void> init() async {
    await Hive.initFlutter();

    // Registrar adapters
    Hive.registerAdapter(TransactionModelAdapter());
    Hive.registerAdapter(CategoryModelAdapter());
    Hive.registerAdapter(GoalModelAdapter());
    Hive.registerAdapter(BudgetModelAdapter());
    Hive.registerAdapter(TransactionTypeAdapter());
    Hive.registerAdapter(FrequencyAdapter());

    // Abrir boxes
    await Future.wait([
      Hive.openBox<TransactionModel>(HiveBoxes.transactions),
      Hive.openBox<CategoryModel>(HiveBoxes.categories),
      Hive.openBox<GoalModel>(HiveBoxes.goals),
      Hive.openBox<BudgetModel>(HiveBoxes.budgets),
      Hive.openBox<Map>(HiveBoxes.syncMetadata),
    ]);
  }

  static Future<void> clearAll() async {
    await Hive.box<TransactionModel>(HiveBoxes.transactions).clear();
    await Hive.box<CategoryModel>(HiveBoxes.categories).clear();
    await Hive.box<GoalModel>(HiveBoxes.goals).clear();
    await Hive.box<BudgetModel>(HiveBoxes.budgets).clear();
  }
}
```

### Box Names

```dart
// lib/core/storage/hive/hive_boxes.dart

abstract class HiveBoxes {
  static const transactions = 'transactions_box';
  static const categories = 'categories_box';
  static const goals = 'goals_box';
  static const budgets = 'budgets_box';
  static const syncMetadata = 'sync_metadata_box';
}
```

### Transaction Adapter (Hive Model)

```dart
// lib/core/storage/hive/adapters/transaction_adapter.dart

import 'package:hive/hive.dart';

part 'transaction_adapter.g.dart';

@HiveType(typeId: 0)
class TransactionModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final double amount;

  @HiveField(3)
  final TransactionTypeModel type;

  @HiveField(4)
  final String categoryId;

  @HiveField(5)
  final String categoryName;

  @HiveField(6)
  final String categoryColor;

  @HiveField(7)
  final DateTime date;

  @HiveField(8)
  final bool isRecurring;

  @HiveField(9)
  final FrequencyModel? frequency;

  @HiveField(10)
  final DateTime? nextOccurrence;

  @HiveField(11)
  final String? note;

  @HiveField(12)
  final DateTime createdAt;

  @HiveField(13)
  final DateTime updatedAt;

  @HiveField(14)
  final bool isSynced;  // 🆕 Para sync

  @HiveField(15)
  final bool isDeleted; // 🆕 Soft delete para sync

  TransactionModel({
    required this.id,
    required this.title,
    required this.amount,
    required this.type,
    required this.categoryId,
    required this.categoryName,
    required this.categoryColor,
    required this.date,
    required this.isRecurring,
    this.frequency,
    this.nextOccurrence,
    this.note,
    required this.createdAt,
    required this.updatedAt,
    this.isSynced = false,
    this.isDeleted = false,
  });
}

@HiveType(typeId: 1)
enum TransactionTypeModel {
  @HiveField(0)
  expense,
  @HiveField(1)
  income,
}

@HiveType(typeId: 2)
enum FrequencyModel {
  @HiveField(0)
  daily,
  @HiveField(1)
  weekly,
  @HiveField(2)
  monthly,
  @HiveField(3)
  yearly,
}
```

### Network Info

```dart
// lib/core/network/network_info.dart

import 'package:connectivity_plus/connectivity_plus.dart';

abstract class NetworkInfo {
  Future<bool> get isConnected;
  Stream<bool> get onConnectivityChanged;
}

class NetworkInfoImpl implements NetworkInfo {
  final Connectivity _connectivity;

  NetworkInfoImpl(this._connectivity);

  @override
  Future<bool> get isConnected async {
    final result = await _connectivity.checkConnectivity();
    return result != ConnectivityResult.none;
  }

  @override
  Stream<bool> get onConnectivityChanged {
    return _connectivity.onConnectivityChanged.map(
      (result) => result != ConnectivityResult.none,
    );
  }
}
```

---

## 4. Feature Transactions: Implementación Completa

### Entity

```dart
// lib/features/transactions/domain/entities/transaction.dart

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:flutter/material.dart';
import '../../../categories/domain/entities/category.dart';

part 'transaction.freezed.dart';

enum TransactionType { expense, income }

enum Frequency { daily, weekly, monthly, yearly }

@freezed
class Transaction with _$Transaction {
  const Transaction._();

  const factory Transaction({
    required String id,
    required double amount,
    required TransactionType type,
    required Category category,
    required DateTime date,
    String? title,
    String? note,
    required bool isRecurring,
    Frequency? frequency,
    DateTime? nextOccurrence,
    required DateTime createdAt,
  }) = _Transaction;

  // ═══════════════════════════════════════════════════
  // COMPUTED PROPERTIES
  // ═══════════════════════════════════════════════════

  /// Monto con signo (negativo para gastos)
  double get signedAmount =>
      type == TransactionType.expense ? -amount : amount;

  /// Monto formateado para mostrar
  String get formattedAmount {
    final sign = type == TransactionType.expense ? '-' : '+';
    return '$sign\$${amount.toStringAsFixed(2)}';
  }

  /// Título para mostrar (usa categoría si no hay título)
  String get displayTitle => title ?? category.name;

  /// Color según tipo
  Color get typeColor =>
      type == TransactionType.expense ? Colors.red : Colors.green;

  /// Icono según tipo
  IconData get typeIcon =>
      type == TransactionType.expense
          ? Icons.arrow_downward
          : Icons.arrow_upward;

  /// Es de hoy?
  bool get isToday {
    final now = DateTime.now();
    return date.year == now.year &&
           date.month == now.month &&
           date.day == now.day;
  }

  /// Label de recurrencia
  String? get frequencyLabel {
    if (!isRecurring || frequency == null) return null;
    return switch (frequency!) {
      Frequency.daily => 'Diario',
      Frequency.weekly => 'Semanal',
      Frequency.monthly => 'Mensual',
      Frequency.yearly => 'Anual',
    };
  }
}
```

### Repository Interface (Domain)

```dart
// lib/features/transactions/domain/repositories/transaction_repository.dart

import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../entities/transaction.dart';

abstract class TransactionRepository {
  /// Obtiene transacciones en un rango de fechas
  Future<Either<Failure, List<Transaction>>> getTransactions({
    required DateTime startDate,
    required DateTime endDate,
    TransactionType? type,
  });

  /// Obtiene una transacción por ID
  Future<Either<Failure, Transaction>> getTransactionById(String id);

  /// Crea una nueva transacción
  Future<Either<Failure, Transaction>> createTransaction(
    CreateTransactionParams params,
  );

  /// Elimina una transacción
  Future<Either<Failure, void>> deleteTransaction(String id);

  /// Obtiene resumen de transacciones
  Future<Either<Failure, TransactionsSummary>> getSummary({
    required DateTime startDate,
    required DateTime endDate,
  });

  /// Sincroniza transacciones locales con servidor
  Future<Either<Failure, void>> syncTransactions();

  /// Stream de cambios (para reactivo)
  Stream<List<Transaction>> watchTransactions({
    required DateTime startDate,
    required DateTime endDate,
  });
}

@freezed
class CreateTransactionParams with _$CreateTransactionParams {
  const factory CreateTransactionParams({
    required double amount,
    required TransactionType type,
    required String categoryId,
    required DateTime date,
    String? title,
    String? note,
    @Default(false) bool isRecurring,
    Frequency? frequency,
  }) = _CreateTransactionParams;
}
```

### Local DataSource

```dart
// lib/features/transactions/data/datasources/transaction_local_datasource.dart

import 'package:hive/hive.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/storage/hive/hive_boxes.dart';
import '../../../../core/storage/hive/adapters/transaction_adapter.dart';

abstract class TransactionLocalDataSource {
  Future<List<TransactionModel>> getTransactions({
    required DateTime startDate,
    required DateTime endDate,
    String? type,
  });

  Future<TransactionModel?> getTransactionById(String id);

  Future<TransactionModel> saveTransaction(TransactionModel transaction);

  Future<void> saveTransactions(List<TransactionModel> transactions);

  Future<void> deleteTransaction(String id);

  Future<List<TransactionModel>> getUnsyncedTransactions();

  Future<void> markAsSynced(List<String> ids);

  Stream<List<TransactionModel>> watchTransactions({
    required DateTime startDate,
    required DateTime endDate,
  });
}

class TransactionLocalDataSourceImpl implements TransactionLocalDataSource {
  final Box<TransactionModel> _box;

  TransactionLocalDataSourceImpl()
      : _box = Hive.box<TransactionModel>(HiveBoxes.transactions);

  @override
  Future<List<TransactionModel>> getTransactions({
    required DateTime startDate,
    required DateTime endDate,
    String? type,
  }) async {
    try {
      final transactions = _box.values.where((tx) {
        if (tx.isDeleted) return false;

        final inRange = tx.date.isAfter(startDate.subtract(const Duration(days: 1))) &&
                        tx.date.isBefore(endDate.add(const Duration(days: 1)));

        if (type != null) {
          final matchesType = tx.type.name.toUpperCase() == type;
          return inRange && matchesType;
        }

        return inRange;
      }).toList();

      // Ordenar por fecha descendente
      transactions.sort((a, b) => b.date.compareTo(a.date));

      return transactions;
    } catch (e) {
      throw CacheException('Error al leer transacciones: $e');
    }
  }

  @override
  Future<TransactionModel?> getTransactionById(String id) async {
    try {
      return _box.get(id);
    } catch (e) {
      throw CacheException('Error al obtener transacción: $e');
    }
  }

  @override
  Future<TransactionModel> saveTransaction(TransactionModel transaction) async {
    try {
      await _box.put(transaction.id, transaction);
      return transaction;
    } catch (e) {
      throw CacheException('Error al guardar transacción: $e');
    }
  }

  @override
  Future<void> saveTransactions(List<TransactionModel> transactions) async {
    try {
      final map = {for (var tx in transactions) tx.id: tx};
      await _box.putAll(map);
    } catch (e) {
      throw CacheException('Error al guardar transacciones: $e');
    }
  }

  @override
  Future<void> deleteTransaction(String id) async {
    try {
      final tx = _box.get(id);
      if (tx != null) {
        // Soft delete para sync
        final deleted = TransactionModel(
          id: tx.id,
          title: tx.title,
          amount: tx.amount,
          type: tx.type,
          categoryId: tx.categoryId,
          categoryName: tx.categoryName,
          categoryColor: tx.categoryColor,
          date: tx.date,
          isRecurring: tx.isRecurring,
          frequency: tx.frequency,
          nextOccurrence: tx.nextOccurrence,
          note: tx.note,
          createdAt: tx.createdAt,
          updatedAt: DateTime.now(),
          isSynced: false,
          isDeleted: true,
        );
        await _box.put(id, deleted);
      }
    } catch (e) {
      throw CacheException('Error al eliminar transacción: $e');
    }
  }

  @override
  Future<List<TransactionModel>> getUnsyncedTransactions() async {
    try {
      return _box.values.where((tx) => !tx.isSynced).toList();
    } catch (e) {
      throw CacheException('Error al obtener transacciones no sincronizadas: $e');
    }
  }

  @override
  Future<void> markAsSynced(List<String> ids) async {
    try {
      for (final id in ids) {
        final tx = _box.get(id);
        if (tx != null && !tx.isDeleted) {
          final synced = TransactionModel(
            id: tx.id,
            title: tx.title,
            amount: tx.amount,
            type: tx.type,
            categoryId: tx.categoryId,
            categoryName: tx.categoryName,
            categoryColor: tx.categoryColor,
            date: tx.date,
            isRecurring: tx.isRecurring,
            frequency: tx.frequency,
            nextOccurrence: tx.nextOccurrence,
            note: tx.note,
            createdAt: tx.createdAt,
            updatedAt: tx.updatedAt,
            isSynced: true,
            isDeleted: tx.isDeleted,
          );
          await _box.put(id, synced);
        } else if (tx != null && tx.isDeleted) {
          // Si está eliminado y sincronizado, borrar permanentemente
          await _box.delete(id);
        }
      }
    } catch (e) {
      throw CacheException('Error al marcar como sincronizado: $e');
    }
  }

  @override
  Stream<List<TransactionModel>> watchTransactions({
    required DateTime startDate,
    required DateTime endDate,
  }) {
    return _box.watch().asyncMap((_) async {
      return getTransactions(startDate: startDate, endDate: endDate);
    });
  }
}
```

### Remote DataSource

```dart
// lib/features/transactions/data/datasources/transaction_remote_datasource.dart

import 'package:dio/dio.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/transaction_dto.dart';

abstract class TransactionRemoteDataSource {
  Future<List<TransactionDto>> getTransactions({
    required DateTime startDate,
    required DateTime endDate,
    String? type,
  });

  Future<TransactionDto> createTransaction(Map<String, dynamic> data);

  Future<void> deleteTransaction(String id, String type);

  Future<void> syncTransactions(List<Map<String, dynamic>> transactions);
}

class TransactionRemoteDataSourceImpl implements TransactionRemoteDataSource {
  final Dio _dio;

  TransactionRemoteDataSourceImpl(this._dio);

  @override
  Future<List<TransactionDto>> getTransactions({
    required DateTime startDate,
    required DateTime endDate,
    String? type,
  }) async {
    try {
      final params = {
        'startDate': startDate.toIso8601String(),
        'endDate': endDate.toIso8601String(),
      };

      // Fetch expenses and incomes
      final results = await Future.wait([
        if (type == null || type == 'EXPENSE')
          _dio.get('/expenses', queryParameters: params),
        if (type == null || type == 'INCOME')
          _dio.get('/incomes', queryParameters: params),
      ]);

      final transactions = <TransactionDto>[];

      for (int i = 0; i < results.length; i++) {
        final txType = (type == null)
            ? (i == 0 ? 'EXPENSE' : 'INCOME')
            : type;

        final list = (results[i].data as List)
            .map((json) => TransactionDto.fromJson({
                  ...json,
                  'type': txType,
                }))
            .toList();

        transactions.addAll(list);
      }

      // Ordenar por fecha
      transactions.sort((a, b) => b.date.compareTo(a.date));

      return transactions;
    } on DioException catch (e) {
      throw ServerException(
        message: e.response?.data?['message'] ?? 'Error del servidor',
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<TransactionDto> createTransaction(Map<String, dynamic> data) async {
    try {
      final type = data['type'] as String;
      final endpoint = type == 'EXPENSE' ? '/expenses' : '/incomes';

      // Remover type del body
      final body = Map<String, dynamic>.from(data)..remove('type');

      final response = await _dio.post(endpoint, data: body);

      return TransactionDto.fromJson({
        ...response.data,
        'type': type,
      });
    } on DioException catch (e) {
      throw ServerException(
        message: e.response?.data?['message'] ?? 'Error al crear transacción',
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<void> deleteTransaction(String id, String type) async {
    try {
      final endpoint = type == 'EXPENSE' ? '/expenses' : '/incomes';
      await _dio.delete('$endpoint/$id');
    } on DioException catch (e) {
      throw ServerException(
        message: e.response?.data?['message'] ?? 'Error al eliminar',
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<void> syncTransactions(List<Map<String, dynamic>> transactions) async {
    try {
      await _dio.post('/sync/transactions', data: {'transactions': transactions});
    } on DioException catch (e) {
      throw ServerException(
        message: 'Error al sincronizar',
        statusCode: e.response?.statusCode,
      );
    }
  }
}
```

### Mapper

```dart
// lib/features/transactions/data/mappers/transaction_mapper.dart

import '../../domain/entities/transaction.dart';
import '../../../categories/domain/entities/category.dart';
import '../models/transaction_dto.dart';
import '../../../../core/storage/hive/adapters/transaction_adapter.dart';

class TransactionMapper {
  // ═══════════════════════════════════════════════════
  // DTO → Entity
  // ═══════════════════════════════════════════════════

  Transaction fromDto(TransactionDto dto) {
    return Transaction(
      id: dto.id,
      amount: dto.amount,
      type: _parseType(dto.type),
      category: Category(
        id: dto.categoryId,
        name: dto.categoryName,
        colorHex: dto.categoryColor,
        isDefault: false,
      ),
      date: dto.date,
      title: dto.title,
      note: dto.note,
      isRecurring: dto.isRecurring,
      frequency: dto.frequency != null ? _parseFrequency(dto.frequency!) : null,
      nextOccurrence: dto.nextOccurrence,
      createdAt: dto.createdAt,
    );
  }

  // ═══════════════════════════════════════════════════
  // Entity → DTO
  // ═══════════════════════════════════════════════════

  TransactionDto toDto(Transaction entity) {
    return TransactionDto(
      id: entity.id,
      title: entity.displayTitle,
      amount: entity.amount,
      type: entity.type.name.toUpperCase(),
      categoryId: entity.category.id,
      categoryName: entity.category.name,
      categoryColor: entity.category.colorHex,
      date: entity.date,
      isRecurring: entity.isRecurring,
      frequency: entity.frequency?.name.toUpperCase(),
      nextOccurrence: entity.nextOccurrence,
      note: entity.note,
      createdAt: entity.createdAt,
    );
  }

  // ═══════════════════════════════════════════════════
  // Hive Model → Entity
  // ═══════════════════════════════════════════════════

  Transaction fromHive(TransactionModel model) {
    return Transaction(
      id: model.id,
      amount: model.amount,
      type: model.type == TransactionTypeModel.expense
          ? TransactionType.expense
          : TransactionType.income,
      category: Category(
        id: model.categoryId,
        name: model.categoryName,
        colorHex: model.categoryColor,
        isDefault: false,
      ),
      date: model.date,
      title: model.title,
      note: model.note,
      isRecurring: model.isRecurring,
      frequency: model.frequency != null
          ? Frequency.values[model.frequency!.index]
          : null,
      nextOccurrence: model.nextOccurrence,
      createdAt: model.createdAt,
    );
  }

  // ═══════════════════════════════════════════════════
  // Entity → Hive Model
  // ═══════════════════════════════════════════════════

  TransactionModel toHive(Transaction entity, {bool isSynced = false}) {
    return TransactionModel(
      id: entity.id,
      title: entity.displayTitle,
      amount: entity.amount,
      type: entity.type == TransactionType.expense
          ? TransactionTypeModel.expense
          : TransactionTypeModel.income,
      categoryId: entity.category.id,
      categoryName: entity.category.name,
      categoryColor: entity.category.colorHex,
      date: entity.date,
      isRecurring: entity.isRecurring,
      frequency: entity.frequency != null
          ? FrequencyModel.values[entity.frequency!.index]
          : null,
      nextOccurrence: entity.nextOccurrence,
      note: entity.note,
      createdAt: entity.createdAt,
      updatedAt: DateTime.now(),
      isSynced: isSynced,
      isDeleted: false,
    );
  }

  // ═══════════════════════════════════════════════════
  // DTO → Hive Model
  // ═══════════════════════════════════════════════════

  TransactionModel dtoToHive(TransactionDto dto) {
    return TransactionModel(
      id: dto.id,
      title: dto.title,
      amount: dto.amount,
      type: dto.type == 'EXPENSE'
          ? TransactionTypeModel.expense
          : TransactionTypeModel.income,
      categoryId: dto.categoryId,
      categoryName: dto.categoryName,
      categoryColor: dto.categoryColor,
      date: dto.date,
      isRecurring: dto.isRecurring,
      frequency: dto.frequency != null
          ? FrequencyModel.values.byName(dto.frequency!.toLowerCase())
          : null,
      nextOccurrence: dto.nextOccurrence,
      note: dto.note,
      createdAt: dto.createdAt,
      updatedAt: DateTime.now(),
      isSynced: true, // Viene del servidor
      isDeleted: false,
    );
  }

  // ═══════════════════════════════════════════════════
  // Helpers
  // ═══════════════════════════════════════════════════

  TransactionType _parseType(String type) {
    return type == 'EXPENSE' ? TransactionType.expense : TransactionType.income;
  }

  Frequency _parseFrequency(String frequency) {
    return Frequency.values.byName(frequency.toLowerCase());
  }
}
```

### Repository Implementation (Offline-First)

```dart
// lib/features/transactions/data/repositories/transaction_repository_impl.dart

import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../datasources/transaction_local_datasource.dart';
import '../datasources/transaction_remote_datasource.dart';
import '../mappers/transaction_mapper.dart';

class TransactionRepositoryImpl implements TransactionRepository {
  final TransactionRemoteDataSource _remoteDataSource;
  final TransactionLocalDataSource _localDataSource;
  final TransactionMapper _mapper;
  final NetworkInfo _networkInfo;

  TransactionRepositoryImpl({
    required TransactionRemoteDataSource remoteDataSource,
    required TransactionLocalDataSource localDataSource,
    required TransactionMapper mapper,
    required NetworkInfo networkInfo,
  })  : _remoteDataSource = remoteDataSource,
        _localDataSource = localDataSource,
        _mapper = mapper,
        _networkInfo = networkInfo;

  @override
  Future<Either<Failure, List<Transaction>>> getTransactions({
    required DateTime startDate,
    required DateTime endDate,
    TransactionType? type,
  }) async {
    final typeStr = type?.name.toUpperCase();

    // SIEMPRE leer de local primero (offline-first)
    try {
      final localData = await _localDataSource.getTransactions(
        startDate: startDate,
        endDate: endDate,
        type: typeStr,
      );

      final transactions = localData.map(_mapper.fromHive).toList();

      // Si hay conexión, sincronizar en background
      if (await _networkInfo.isConnected) {
        _syncInBackground(startDate, endDate, typeStr);
      }

      return Right(transactions);
    } on CacheException catch (e) {
      return Left(Failure.cache(message: e.message));
    }
  }

  /// Sincroniza datos del servidor en background
  Future<void> _syncInBackground(
    DateTime startDate,
    DateTime endDate,
    String? type,
  ) async {
    try {
      final remoteData = await _remoteDataSource.getTransactions(
        startDate: startDate,
        endDate: endDate,
        type: type,
      );

      // Convertir a modelos Hive y guardar
      final models = remoteData.map(_mapper.dtoToHive).toList();
      await _localDataSource.saveTransactions(models);
    } catch (_) {
      // Ignorar errores en sync background
    }
  }

  @override
  Future<Either<Failure, Transaction>> createTransaction(
    CreateTransactionParams params,
  ) async {
    try {
      // Crear entidad local primero
      final id = DateTime.now().millisecondsSinceEpoch.toString();
      final transaction = Transaction(
        id: id,
        amount: params.amount,
        type: params.type,
        category: Category(
          id: params.categoryId,
          name: '', // Se llenará después
          colorHex: '',
          isDefault: false,
        ),
        date: params.date,
        title: params.title,
        note: params.note,
        isRecurring: params.isRecurring,
        frequency: params.frequency,
        nextOccurrence: params.isRecurring
            ? _calculateNextOccurrence(params.date, params.frequency!)
            : null,
        createdAt: DateTime.now(),
      );

      // Guardar en local (no sincronizado)
      final model = _mapper.toHive(transaction, isSynced: false);
      await _localDataSource.saveTransaction(model);

      // Si hay conexión, intentar crear en servidor
      if (await _networkInfo.isConnected) {
        try {
          final dto = await _remoteDataSource.createTransaction({
            'title': params.title ?? '',
            'amount': params.amount,
            'type': params.type.name.toUpperCase(),
            'category': params.categoryId,
            'date': params.date.toIso8601String(),
            'isRecurring': params.isRecurring,
            if (params.frequency != null)
              'frequency': params.frequency!.name.toUpperCase(),
            if (params.note != null) 'note': params.note,
          });

          // Actualizar local con ID del servidor y marcar sincronizado
          final syncedModel = _mapper.dtoToHive(dto);
          await _localDataSource.deleteTransaction(id); // Borrar temporal
          await _localDataSource.saveTransaction(syncedModel);

          return Right(_mapper.fromDto(dto));
        } on ServerException {
          // Si falla el servidor, devolver la versión local
          return Right(transaction);
        }
      }

      return Right(transaction);
    } on CacheException catch (e) {
      return Left(Failure.cache(message: e.message));
    }
  }

  @override
  Future<Either<Failure, void>> deleteTransaction(String id) async {
    try {
      // Soft delete en local
      await _localDataSource.deleteTransaction(id);

      // Si hay conexión, eliminar en servidor
      if (await _networkInfo.isConnected) {
        final tx = await _localDataSource.getTransactionById(id);
        if (tx != null) {
          try {
            await _remoteDataSource.deleteTransaction(
              id,
              tx.type.name.toUpperCase(),
            );
            // Marcar como sincronizado (se eliminará)
            await _localDataSource.markAsSynced([id]);
          } catch (_) {
            // Se sincronizará después
          }
        }
      }

      return const Right(null);
    } on CacheException catch (e) {
      return Left(Failure.cache(message: e.message));
    }
  }

  @override
  Future<Either<Failure, Transaction>> getTransactionById(String id) async {
    try {
      final model = await _localDataSource.getTransactionById(id);
      if (model == null) {
        return const Left(Failure.notFound());
      }
      return Right(_mapper.fromHive(model));
    } on CacheException catch (e) {
      return Left(Failure.cache(message: e.message));
    }
  }

  @override
  Future<Either<Failure, TransactionsSummary>> getSummary({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final result = await getTransactions(
      startDate: startDate,
      endDate: endDate,
    );

    return result.map((transactions) {
      double totalIncome = 0;
      double totalExpenses = 0;
      final expensesByCategory = <String, double>{};

      for (final tx in transactions) {
        if (tx.type == TransactionType.income) {
          totalIncome += tx.amount;
        } else {
          totalExpenses += tx.amount;
          expensesByCategory.update(
            tx.category.id,
            (value) => value + tx.amount,
            ifAbsent: () => tx.amount,
          );
        }
      }

      return TransactionsSummary(
        totalIncome: totalIncome,
        totalExpenses: totalExpenses,
        totalSavings: 0, // Se calcula en otro lugar
        transactionCount: transactions.length,
        expensesByCategory: expensesByCategory,
      );
    });
  }

  @override
  Future<Either<Failure, void>> syncTransactions() async {
    if (!await _networkInfo.isConnected) {
      return const Left(Failure.network());
    }

    try {
      // Obtener transacciones no sincronizadas
      final unsynced = await _localDataSource.getUnsyncedTransactions();

      if (unsynced.isEmpty) {
        return const Right(null);
      }

      // Enviar al servidor
      final data = unsynced.map((tx) => {
        'id': tx.id,
        'title': tx.title,
        'amount': tx.amount,
        'type': tx.type.name.toUpperCase(),
        'categoryId': tx.categoryId,
        'date': tx.date.toIso8601String(),
        'isRecurring': tx.isRecurring,
        'frequency': tx.frequency?.name.toUpperCase(),
        'note': tx.note,
        'isDeleted': tx.isDeleted,
      }).toList();

      await _remoteDataSource.syncTransactions(data);

      // Marcar como sincronizadas
      await _localDataSource.markAsSynced(
        unsynced.map((tx) => tx.id).toList(),
      );

      return const Right(null);
    } on ServerException catch (e) {
      return Left(Failure.server(message: e.message));
    } on CacheException catch (e) {
      return Left(Failure.cache(message: e.message));
    }
  }

  @override
  Stream<List<Transaction>> watchTransactions({
    required DateTime startDate,
    required DateTime endDate,
  }) {
    return _localDataSource
        .watchTransactions(startDate: startDate, endDate: endDate)
        .map((models) => models.map(_mapper.fromHive).toList());
  }

  DateTime _calculateNextOccurrence(DateTime date, Frequency frequency) {
    return switch (frequency) {
      Frequency.daily => date.add(const Duration(days: 1)),
      Frequency.weekly => date.add(const Duration(days: 7)),
      Frequency.monthly => DateTime(date.year, date.month + 1, date.day),
      Frequency.yearly => DateTime(date.year + 1, date.month, date.day),
    };
  }
}
```

### Use Cases

```dart
// lib/features/transactions/domain/usecases/get_transactions.dart

import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../entities/transaction.dart';
import '../repositories/transaction_repository.dart';

class GetTransactions {
  final TransactionRepository _repository;

  GetTransactions(this._repository);

  Future<Either<Failure, List<Transaction>>> call({
    required DateTime startDate,
    required DateTime endDate,
    TransactionType? type,
  }) {
    return _repository.getTransactions(
      startDate: startDate,
      endDate: endDate,
      type: type,
    );
  }
}
```

```dart
// lib/features/transactions/domain/usecases/create_transaction.dart

import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../entities/transaction.dart';
import '../repositories/transaction_repository.dart';

class CreateTransaction {
  final TransactionRepository _repository;

  CreateTransaction(this._repository);

  Future<Either<Failure, Transaction>> call(CreateTransactionParams params) {
    // Validaciones de negocio
    if (params.amount <= 0) {
      return Future.value(
        const Left(Failure.validation(message: 'El monto debe ser mayor a 0')),
      );
    }

    if (params.isRecurring && params.frequency == null) {
      return Future.value(
        const Left(Failure.validation(
          message: 'Selecciona una frecuencia para transacciones recurrentes',
        )),
      );
    }

    return _repository.createTransaction(params);
  }
}
```

```dart
// lib/features/transactions/domain/usecases/delete_transaction.dart

import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../repositories/transaction_repository.dart';

class DeleteTransaction {
  final TransactionRepository _repository;

  DeleteTransaction(this._repository);

  Future<Either<Failure, void>> call(String id) {
    if (id.isEmpty) {
      return Future.value(
        const Left(Failure.validation(message: 'ID inválido')),
      );
    }

    return _repository.deleteTransaction(id);
  }
}
```

```dart
// lib/features/transactions/domain/usecases/get_transactions_summary.dart

import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../entities/transaction.dart';
import '../repositories/transaction_repository.dart';

class GetTransactionsSummary {
  final TransactionRepository _repository;

  GetTransactionsSummary(this._repository);

  Future<Either<Failure, TransactionsSummary>> call({
    required DateTime startDate,
    required DateTime endDate,
  }) {
    return _repository.getSummary(startDate: startDate, endDate: endDate);
  }
}
```

```dart
// lib/features/transactions/domain/usecases/sync_transactions.dart

import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../repositories/transaction_repository.dart';

class SyncTransactions {
  final TransactionRepository _repository;

  SyncTransactions(this._repository);

  Future<Either<Failure, void>> call() {
    return _repository.syncTransactions();
  }
}
```

### Providers

```dart
// lib/features/transactions/presentation/providers/transaction_providers.dart

import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../../domain/usecases/get_transactions.dart';
import '../../domain/usecases/create_transaction.dart';
import '../../domain/usecases/delete_transaction.dart';
import '../../data/repositories/transaction_repository_impl.dart';
import '../../data/datasources/transaction_local_datasource.dart';
import '../../data/datasources/transaction_remote_datasource.dart';
import '../../data/mappers/transaction_mapper.dart';

part 'transaction_providers.g.dart';

// ═══════════════════════════════════════════════════════════════════
// INFRASTRUCTURE PROVIDERS
// ═══════════════════════════════════════════════════════════════════

@riverpod
TransactionMapper transactionMapper(Ref ref) => TransactionMapper();

@riverpod
TransactionLocalDataSource transactionLocalDataSource(Ref ref) {
  return TransactionLocalDataSourceImpl();
}

@riverpod
TransactionRemoteDataSource transactionRemoteDataSource(Ref ref) {
  return TransactionRemoteDataSourceImpl(ref.watch(dioProvider));
}

@riverpod
TransactionRepository transactionRepository(Ref ref) {
  return TransactionRepositoryImpl(
    remoteDataSource: ref.watch(transactionRemoteDataSourceProvider),
    localDataSource: ref.watch(transactionLocalDataSourceProvider),
    mapper: ref.watch(transactionMapperProvider),
    networkInfo: ref.watch(networkInfoProvider),
  );
}

// ═══════════════════════════════════════════════════════════════════
// USE CASE PROVIDERS
// ═══════════════════════════════════════════════════════════════════

@riverpod
GetTransactions getTransactions(Ref ref) {
  return GetTransactions(ref.watch(transactionRepositoryProvider));
}

@riverpod
CreateTransaction createTransaction(Ref ref) {
  return CreateTransaction(ref.watch(transactionRepositoryProvider));
}

@riverpod
DeleteTransaction deleteTransaction(Ref ref) {
  return DeleteTransaction(ref.watch(transactionRepositoryProvider));
}

// ═══════════════════════════════════════════════════════════════════
// UI STATE PROVIDERS
// ═══════════════════════════════════════════════════════════════════

@freezed
class TransactionsFilter with _$TransactionsFilter {
  const factory TransactionsFilter({
    @Default(DateRangeType.month) DateRangeType rangeType,
    DateTime? customStart,
    DateTime? customEnd,
    TransactionType? type,
  }) = _TransactionsFilter;
}

@riverpod
class TransactionsFilterNotifier extends _$TransactionsFilterNotifier {
  @override
  TransactionsFilter build() => const TransactionsFilter();

  void setRangeType(DateRangeType type) {
    state = state.copyWith(rangeType: type);
  }

  void setType(TransactionType? type) {
    state = state.copyWith(type: type);
  }

  void setCustomRange(DateTime start, DateTime end) {
    state = state.copyWith(
      rangeType: DateRangeType.custom,
      customStart: start,
      customEnd: end,
    );
  }

  void reset() {
    state = const TransactionsFilter();
  }
}

@riverpod
Future<List<Transaction>> transactions(Ref ref) async {
  final filter = ref.watch(transactionsFilterNotifierProvider);
  final getTransactions = ref.watch(getTransactionsProvider);

  final dateRange = filter.dateRange;

  final result = await getTransactions(
    startDate: dateRange.start,
    endDate: dateRange.end,
    type: filter.type,
  );

  return result.fold(
    (failure) => throw Exception(failure.displayMessage),
    (transactions) => transactions,
  );
}

@riverpod
Map<String, List<Transaction>> groupedTransactions(Ref ref) {
  final transactions = ref.watch(transactionsProvider).valueOrNull ?? [];
  return _groupByDate(transactions);
}

Map<String, List<Transaction>> _groupByDate(List<Transaction> transactions) {
  final grouped = <String, List<Transaction>>{};
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final yesterday = today.subtract(const Duration(days: 1));

  for (final tx in transactions) {
    final txDate = DateTime(tx.date.year, tx.date.month, tx.date.day);

    String key;
    if (txDate == today) {
      key = 'Hoy';
    } else if (txDate == yesterday) {
      key = 'Ayer';
    } else {
      key = DateFormat('EEEE d', 'es').format(tx.date);
    }

    grouped.putIfAbsent(key, () => []).add(tx);
  }

  return grouped;
}
```

---

## 5. Home Feature (Solo Agregaciones)

```dart
// lib/features/home/domain/usecases/get_home_summary.dart

import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../entities/home_summary.dart';
import '../../../transactions/domain/repositories/transaction_repository.dart';
import '../../../goals/domain/repositories/goal_repository.dart';
import '../../../budgets/domain/repositories/budget_repository.dart';

class GetHomeSummary {
  final TransactionRepository _transactionRepository;
  final GoalRepository _goalRepository;
  final BudgetRepository _budgetRepository;

  GetHomeSummary({
    required TransactionRepository transactionRepository,
    required GoalRepository goalRepository,
    required BudgetRepository budgetRepository,
  })  : _transactionRepository = transactionRepository,
        _goalRepository = goalRepository,
        _budgetRepository = budgetRepository;

  Future<Either<Failure, HomeSummary>> call() async {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final endOfMonth = DateTime(now.year, now.month + 1, 0);

    // Obtener datos en paralelo
    final results = await Future.wait([
      _transactionRepository.getSummary(
        startDate: startOfMonth,
        endDate: endOfMonth,
      ),
      _transactionRepository.getTransactions(
        startDate: startOfMonth,
        endDate: endOfMonth,
      ),
      _goalRepository.getGoals(),
      _budgetRepository.getBudgetsWithSpending(
        startDate: startOfMonth,
        endDate: endOfMonth,
      ),
    ]);

    final summaryResult = results[0] as Either<Failure, TransactionsSummary>;
    final transactionsResult = results[1] as Either<Failure, List<Transaction>>;
    final goalsResult = results[2] as Either<Failure, List<Goal>>;
    final budgetsResult = results[3] as Either<Failure, List<BudgetWithSpending>>;

    // Combinar resultados
    return summaryResult.flatMap((summary) {
      return transactionsResult.flatMap((transactions) {
        return goalsResult.flatMap((goals) {
          return budgetsResult.map((budgets) {
            final totalSavings = goals.fold<double>(
              0,
              (sum, g) => sum + g.currentAmount,
            );

            final totalBudget = budgets.fold<double>(
              0,
              (sum, b) => sum + b.budget.amount,
            );

            final totalSpent = budgets.fold<double>(
              0,
              (sum, b) => sum + b.spent,
            );

            return HomeSummary(
              balance: summary.totalIncome - summary.totalExpenses - totalSavings,
              totalIncome: summary.totalIncome,
              totalExpenses: summary.totalExpenses,
              totalSavings: totalSavings,
              budgetTotal: totalBudget,
              budgetSpent: totalSpent,
              budgetPercent: totalBudget > 0 ? (totalSpent / totalBudget) : 0,
              recentTransactions: transactions.take(3).toList(),
              expensesByCategory: summary.expensesByCategory,
            );
          });
        });
      });
    });
  }
}
```

---

## 6. Orden de Implementación

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                          ORDEN DE IMPLEMENTACIÓN                            │
├─────────────────────────────────────────────────────────────────────────────┤
│                                                                             │
│  🔥 FASE 1: CORE (Obligatorio primero)                                     │
│  ────────────────────────────────────────────────────────────────────────  │
│  □ core/errors/           → failures.dart, exceptions.dart, either.dart    │
│  □ core/network/          → network_info.dart                              │
│  □ core/storage/hive/     → hive_init.dart, adapters/                      │
│  □ core/api/              → api_client.dart, interceptors                  │
│  □ core/theme/            → colors, typography, spacing                    │
│  □ core/router/           → app_router.dart, routes.dart                   │
│  □ core/providers/        → dio, hive, connectivity providers              │
│                                                                             │
│  🔥 FASE 2: TRANSACTIONS (60% de la app)                                   │
│  ────────────────────────────────────────────────────────────────────────  │
│  □ domain/entities/       → transaction.dart                               │
│  □ domain/repositories/   → transaction_repository.dart (abstract)        │
│  □ data/models/           → transaction_dto.dart                           │
│  □ data/mappers/          → transaction_mapper.dart                        │
│  □ data/datasources/      → local + remote                                 │
│  □ data/repositories/     → transaction_repository_impl.dart              │
│  □ domain/usecases/       → get, create, delete, sync                     │
│  □ presentation/providers/→ transaction_providers.dart                    │
│  □ presentation/screens/  → transactions_screen.dart                      │
│  □ presentation/widgets/  → quick_add_sheet.dart                          │
│                                                                             │
│  🔥 FASE 3: HOME (Agregaciones)                                            │
│  ────────────────────────────────────────────────────────────────────────  │
│  □ domain/entities/       → home_summary.dart                              │
│  □ domain/usecases/       → get_home_summary.dart                          │
│  □ presentation/          → home_screen + widgets                          │
│                                                                             │
│  🔥 FASE 4: GOALS + BUDGETS                                                │
│  ────────────────────────────────────────────────────────────────────────  │
│  □ goals/                 → Mismo patrón que transactions                  │
│  □ budgets/               → Mismo patrón que transactions                  │
│                                                                             │
│  🔥 FASE 5: CATEGORIES + RECURRING + PROJECTIONS                           │
│  ────────────────────────────────────────────────────────────────────────  │
│  □ categories/            → CRUD básico                                    │
│  □ recurring/             → Vista de recurrentes                           │
│  □ projections/           → Cálculos de proyección                         │
│                                                                             │
│  🔥 FASE 6: SYNC + POLISH                                                  │
│  ────────────────────────────────────────────────────────────────────────  │
│  □ Sync manager           → Sincronización automática                      │
│  □ Offline banner         → Indicador de estado                            │
│  □ Error handling UI      → Snackbars, retry                               │
│  □ Loading states         → Skeletons                                      │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

## Dependencias Actualizadas

```yaml
# pubspec.yaml

dependencies:
  flutter:
    sdk: flutter

  # State Management
  flutter_riverpod: ^2.5.1
  riverpod_annotation: ^2.3.5

  # Routing
  go_router: ^14.2.0

  # Networking
  dio: ^5.4.3+1
  connectivity_plus: ^6.0.3

  # Local Storage
  hive: ^2.2.3
  hive_flutter: ^1.1.0

  # Data Classes
  freezed_annotation: ^2.4.1
  json_annotation: ^4.8.1

  # Functional Programming
  fpdart: ^1.1.0

  # UI
  fl_chart: ^0.68.0
  lucide_icons: ^0.257.0

  # Utils
  intl: ^0.19.0
  uuid: ^4.4.0

dev_dependencies:
  build_runner: ^2.4.9
  freezed: ^2.5.2
  json_serializable: ^6.7.1
  riverpod_generator: ^2.4.0
  riverpod_lint: ^2.3.10
  hive_generator: ^2.0.1
```

---

*Arquitectura Offline-First para Control Financiero Personal*
