import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';
import 'core/router/app_router.dart';
import 'core/api/api_client.dart';
import 'features/expenses/repositories/expenses_repository.dart';
import 'features/incomes/repositories/incomes_repository.dart';
import 'features/dashboard/providers/dashboard_provider.dart';
import 'features/categories/repositories/categories_repository.dart';
import 'features/budgets/repositories/budgets_repository.dart';
import 'features/savings/repositories/savings_repository.dart';

void main() async {
  await dotenv.load(fileName: ".env");
  
  final apiClient = ApiClient();
  final expensesRepo = ExpensesRepository(apiClient);
  final incomesRepo = IncomesRepository(apiClient);
  final categoriesRepo = CategoriesRepository(apiClient);
  final budgetsRepo = BudgetsRepository(apiClient);
  final savingsRepo = SavingsRepository(apiClient);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => DashboardProvider(
            expensesRepo, 
            incomesRepo,
            categoriesRepo,
            budgetsRepo,
            savingsRepo,
          )..loadData(),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Control Financiero',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
        fontFamily: 'Inter',
      ),
      routerConfig: appRouter,
    );
  }
}
