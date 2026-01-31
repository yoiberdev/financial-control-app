/// Nombres de las cajas de Hive (constantes)
abstract class HiveBoxes {
  // Cajas de datos principales
  static const String transactions = 'transactions_box';
  static const String categories = 'categories_box';
  static const String goals = 'goals_box';
  static const String budgets = 'budgets_box';
  static const String recurringPatterns = 'recurring_patterns_box';

  // Cajas de metadata
  static const String syncMetadata = 'sync_metadata_box';
  static const String settings = 'settings_box';

  /// Lista de todas las cajas para limpieza
  static const List<String> all = [
    transactions,
    categories,
    goals,
    budgets,
    recurringPatterns,
    syncMetadata,
    settings,
  ];
}

/// Type IDs para los adaptadores de Hive
/// IMPORTANTE: Nunca cambiar estos IDs después de producción
abstract class HiveTypeIds {
  // Modelos principales
  static const int transaction = 0;
  static const int category = 1;
  static const int goal = 2;
  static const int budget = 3;

  // Enums
  static const int transactionType = 10;
  static const int frequency = 11;
  static const int budgetPeriod = 12;
}
