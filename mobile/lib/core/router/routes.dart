/// Definición de rutas de la aplicación
abstract class Routes {
  // ═══════════════════════════════════════════════════════════════════
  // TAB ROUTES (Bottom Navigation)
  // ═══════════════════════════════════════════════════════════════════
  static const String home = '/';
  static const String transactions = '/transactions';
  static const String goals = '/goals';
  static const String settings = '/settings';

  // ═══════════════════════════════════════════════════════════════════
  // TRANSACTIONS SUB-ROUTES
  // ═══════════════════════════════════════════════════════════════════
  static const String transactionDetail = '/transactions/:id';
  static String transactionDetailPath(String id) => '/transactions/$id';

  // ═══════════════════════════════════════════════════════════════════
  // GOALS SUB-ROUTES
  // ═══════════════════════════════════════════════════════════════════
  static const String goalDetail = '/goals/:id';
  static String goalDetailPath(String id) => '/goals/$id';

  // ═══════════════════════════════════════════════════════════════════
  // SETTINGS SUB-ROUTES
  // ═══════════════════════════════════════════════════════════════════
  static const String budgets = '/settings/budgets';
  static const String categories = '/settings/categories';
  static const String recurring = '/settings/recurring';

  /// Alias for navigation from any screen
  static const String settingsRecurring = '/settings/recurring';

  // ═══════════════════════════════════════════════════════════════════
  // MODAL ROUTES (Full Screen)
  // ═══════════════════════════════════════════════════════════════════
  static const String quickAdd = '/quick-add';
  static const String projections = '/projections';

  // ═══════════════════════════════════════════════════════════════════
  // HELPERS
  // ═══════════════════════════════════════════════════════════════════

  /// Verifica si una ruta es un tab principal
  static bool isMainTab(String path) {
    return path == home ||
        path == transactions ||
        path == goals ||
        path == settings;
  }

  /// Obtiene el índice del tab basado en la ruta
  static int getTabIndex(String path) {
    if (path.startsWith(transactions)) return 1;
    if (path.startsWith(goals)) return 2;
    if (path.startsWith(settings)) return 3;
    return 0; // Home por defecto
  }
}

/// Nombres de rutas para navegación nombrada
abstract class RouteNames {
  static const String home = 'home';
  static const String transactions = 'transactions';
  static const String transactionDetail = 'transaction-detail';
  static const String goals = 'goals';
  static const String goalDetail = 'goal-detail';
  static const String settings = 'settings';
  static const String budgets = 'budgets';
  static const String categories = 'categories';
  static const String recurring = 'recurring';
  static const String quickAdd = 'quick-add';
  static const String projections = 'projections';
}
