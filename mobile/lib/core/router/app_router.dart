import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/budgets/presentation/screens/budgets_screen.dart';
import '../../features/goals/presentation/screens/goals_screen.dart';
import '../../features/transactions/presentation/screens/recurring_manager_screen.dart';
import '../../features/transactions/presentation/screens/transactions_screen.dart';
import 'routes.dart';

/// Keys para los navigators
final rootNavigatorKey = GlobalKey<NavigatorState>();
final shellNavigatorKey = GlobalKey<NavigatorState>();

/// Provider para el router
final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: Routes.home,
    debugLogDiagnostics: true,
    routes: [
      // ═══════════════════════════════════════════════════════════════════
      // SHELL ROUTE (Bottom Navigation)
      // ═══════════════════════════════════════════════════════════════════
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainShell(navigationShell: navigationShell);
        },
        branches: [
          // TAB 0: Home
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.home,
                name: RouteNames.home,
                builder: (context, state) => const PlaceholderScreen(title: 'Home'),
              ),
            ],
          ),

          // TAB 1: Transactions
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.transactions,
                name: RouteNames.transactions,
                builder: (context, state) => const TransactionsScreen(),
                routes: [
                  GoRoute(
                    path: ':id',
                    name: RouteNames.transactionDetail,
                    builder: (context, state) {
                      final id = state.pathParameters['id']!;
                      return PlaceholderScreen(title: 'Transacción $id');
                    },
                  ),
                ],
              ),
            ],
          ),

          // TAB 2: Goals
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.goals,
                name: RouteNames.goals,
                builder: (context, state) => const GoalsScreen(),
                routes: [
                  GoRoute(
                    path: ':id',
                    name: RouteNames.goalDetail,
                    builder: (context, state) {
                      final id = state.pathParameters['id']!;
                      return PlaceholderScreen(title: 'Meta $id');
                    },
                  ),
                ],
              ),
            ],
          ),

          // TAB 3: Settings
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.settings,
                name: RouteNames.settings,
                builder: (context, state) => const PlaceholderScreen(title: 'Configuración'),
                routes: [
                  GoRoute(
                    path: 'budgets',
                    name: RouteNames.budgets,
                    builder: (context, state) => const BudgetsScreen(),
                  ),
                  GoRoute(
                    path: 'categories',
                    name: RouteNames.categories,
                    builder: (context, state) => const PlaceholderScreen(title: 'Categorías'),
                  ),
                  GoRoute(
                    path: 'recurring',
                    name: RouteNames.recurring,
                    builder: (context, state) => const RecurringManagerScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),

      // ═══════════════════════════════════════════════════════════════════
      // MODAL ROUTES (Full Screen, fuera del shell)
      // ═══════════════════════════════════════════════════════════════════
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: Routes.quickAdd,
        name: RouteNames.quickAdd,
        pageBuilder: (context, state) {
          return CustomTransitionPage(
            key: state.pageKey,
            child: const PlaceholderScreen(title: 'Nuevo Movimiento'),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 1),
                  end: Offset.zero,
                ).animate(CurvedAnimation(
                  parent: animation,
                  curve: Curves.easeInOut,
                )),
                child: child,
              );
            },
          );
        },
      ),

      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: Routes.projections,
        name: RouteNames.projections,
        pageBuilder: (context, state) {
          return MaterialPage(
            key: state.pageKey,
            fullscreenDialog: true,
            child: const PlaceholderScreen(title: 'Proyecciones'),
          );
        },
      ),
    ],
  );
});

/// Shell principal con Bottom Navigation
class MainShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const MainShell({
    super.key,
    required this.navigationShell,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      floatingActionButton: FloatingActionButton(
        heroTag: null,
        backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
        foregroundColor: Theme.of(context).colorScheme.onSecondaryContainer,
        onPressed: () => context.push(Routes.quickAdd),
        child: const Icon(Icons.add),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) => _onItemTapped(context, index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.swap_horiz_outlined),
            selectedIcon: Icon(Icons.swap_horiz),
            label: 'Flujo',
          ),
          NavigationDestination(
            icon: Icon(Icons.flag_outlined),
            selectedIcon: Icon(Icons.flag),
            label: 'Metas',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Config',
          ),
        ],
      ),
    );
  }

  void _onItemTapped(BuildContext context, int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }
}

/// Placeholder temporal para pantallas no implementadas
class PlaceholderScreen extends StatelessWidget {
  final String title;

  const PlaceholderScreen({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.construction,
              size: 64,
              color: Theme.of(context).colorScheme.outline,
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'Próximamente',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.outline,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
