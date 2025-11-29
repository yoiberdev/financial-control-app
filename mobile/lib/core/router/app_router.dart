import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import '../../features/dashboard/screens/dashboard_screen.dart';
import '../../features/expenses/screens/expenses_screen.dart';
import '../../features/expenses/screens/recurring_manager_screen.dart';
import '../../features/incomes/screens/incomes_screen.dart';
import '../../features/budgets/screens/budgets_screen.dart';
import '../../features/savings/screens/savings_screen.dart';
import '../../features/categories/screens/category_manager_screen.dart';
import '../../features/projections/screens/projections_screen.dart';
import '../../shared/widgets/app_scaffold.dart';
import '../../shared/screens/add_transaction_screen.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

final appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/',
  routes: [
    ShellRoute(
      navigatorKey: _shellNavigatorKey,
      builder: (context, state, child) {
        return AppScaffold(child: child);
      },
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const DashboardScreen(),
        ),
        GoRoute(
          path: '/expenses',
          builder: (context, state) => const ExpensesScreen(),
        ),
        GoRoute(
          path: '/incomes',
          builder: (context, state) => const IncomesScreen(),
        ),
        GoRoute(
          path: '/budgets',
          builder: (context, state) => const BudgetsScreen(),
        ),
        GoRoute(
          path: '/savings',
          builder: (context, state) => const SavingsScreen(),
        ),
        GoRoute(
          path: '/categories',
          builder: (context, state) => const CategoryManagerScreen(),
        ),
      ],
    ),
    GoRoute(
      path: '/add',
      parentNavigatorKey: _rootNavigatorKey, // Fullscreen
      builder: (context, state) => const AddTransactionScreen(),
    ),
    GoRoute(
      path: '/recurring',
      parentNavigatorKey: _rootNavigatorKey, // Fullscreen
      builder: (context, state) => const RecurringManagerScreen(),
    ),
    GoRoute(
      path: '/projections',
      parentNavigatorKey: _rootNavigatorKey, // Fullscreen
      builder: (context, state) => const ProjectionsScreen(),
    ),
  ],
);
