import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/confirm_dialog.dart';
import '../../../../shared/widgets/shimmer_box.dart';
import '../../../transactions/presentation/providers/recurring_pattern_providers.dart';
import '../../domain/entities/budget.dart';
import '../providers/budget_providers.dart';
import '../widgets/budget_card.dart';
import 'create_budget_sheet.dart';

/// Pantalla principal de presupuestos
class BudgetsScreen extends ConsumerStatefulWidget {
  const BudgetsScreen({super.key});

  @override
  ConsumerState<BudgetsScreen> createState() => _BudgetsScreenState();
}

class _BudgetsScreenState extends ConsumerState<BudgetsScreen> {
  @override
  Widget build(BuildContext context) {
    final budgetsAsync = ref.watch(budgetsStreamProvider);

    // Listener para feedback de operaciones CRUD
    ref.listen<BudgetState>(budgetNotifierProvider, (prev, next) {
      if (!mounted) return;
      if (next.errorMessage != null && next.errorMessage != prev?.errorMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.errorMessage!),
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppTheme.error,
          ),
        );
        ref.read(budgetNotifierProvider.notifier).clearError();
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Presupuestos'),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(budgetsStreamProvider);
          ref.invalidate(periodSpendingProvider);
          await Future.delayed(const Duration(milliseconds: 500));
        },
        child: budgetsAsync.when(
          data: (result) => result.fold(
            (failure) => _ErrorWidget(
              message: failure.displayMessage,
              onRetry: () => ref.invalidate(budgetsStreamProvider),
            ),
            (budgets) => budgets.isEmpty
                ? _EmptyState(onCreateFirst: _showCreateSheet)
                : _BudgetList(
                    budgets: budgets,
                    onEdit: _showEditSheet,
                    onDelete: _deleteBudget,
                  ),
          ),
          loading: () => const _LoadingState(),
          error: (error, _) => _ErrorWidget(
            message: error.toString(),
            onRetry: () => ref.invalidate(budgetsStreamProvider),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
        foregroundColor: Theme.of(context).colorScheme.onSecondaryContainer,
        onPressed: _showCreateSheet,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Nuevo Presupuesto'),
      ),
    );
  }

  void _showCreateSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const CreateBudgetSheet(),
    );
  }

  void _showEditSheet(Budget budget) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => CreateBudgetSheet(budget: budget),
    );
  }

  void _deleteBudget(Budget budget) async {
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Eliminar Presupuesto',
      message: '¿Estás seguro de eliminar "${budget.name}"?',
      confirmText: 'Eliminar',
      type: DialogType.danger,
    );

    if (confirmed == true && mounted) {
      final success = await ref.read(budgetNotifierProvider.notifier).delete(budget.id);
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Presupuesto eliminado'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }
}

// ═══════════════════════════════════════════════════════════════════
// Budget List (with spending integration)
// ═══════════════════════════════════════════════════════════════════

class _BudgetList extends ConsumerWidget {
  final List<Budget> budgets;
  final ValueChanged<Budget> onEdit;
  final ValueChanged<Budget> onDelete;

  const _BudgetList({
    required this.budgets,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView.builder(
      padding: const EdgeInsets.only(top: 8, bottom: 80),
      itemCount: budgets.length,
      itemBuilder: (context, index) {
        final budget = budgets[index];
        return _BudgetCardWithSpending(
          budget: budget,
          onEdit: () => onEdit(budget),
          onDelete: () => onDelete(budget),
        );
      },
    );
  }
}

/// Wrapper que obtiene el gasto real para cada presupuesto
class _BudgetCardWithSpending extends ConsumerWidget {
  final Budget budget;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _BudgetCardWithSpending({
    required this.budget,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spendingAsync = ref.watch(periodSpendingProvider(budget.period));
    final recurringImpact = ref.watch(budgetRecurringImpactProvider(budget));

    final spent = spendingAsync.whenOrNull(
      data: (result) => result.fold(
        (_) => 0.0,
        (summary) {
          // Si tiene categoría, gasto de esa categoría; sino, total general
          if (budget.categoryId != null && budget.categoryId!.isNotEmpty) {
            return summary.byCategory[budget.categoryId] ?? 0.0;
          }
          return summary.totalExpense;
        },
      ),
    ) ?? 0.0;

    return BudgetCard(
      budget: budget,
      spent: spent,
      recurringImpact: recurringImpact,
      onEdit: onEdit,
      onDelete: onDelete,
    );
  }

  // Las alertas de warning/exceeded se manejan visualmente
  // via el badge en BudgetCard (_StatusBadge)
}

// ═══════════════════════════════════════════════════════════════════
// States: Empty, Loading, Error
// ═══════════════════════════════════════════════════════════════════

class _EmptyState extends StatelessWidget {
  final VoidCallback? onCreateFirst;

  const _EmptyState({this.onCreateFirst});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.account_balance_wallet_rounded,
              size: 80,
              color: colors.onSurfaceVariant.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'Sin presupuestos',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Crea tu primer presupuesto para\ncontrolar tus gastos por categoría',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
            ),
            if (onCreateFirst != null) ...[
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: onCreateFirst,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Crear presupuesto'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _LoadingState extends StatelessWidget {
  const _LoadingState();

  @override
  Widget build(BuildContext context) {
    return ShimmerGroup(
      child: ListView.builder(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: 4,
        itemBuilder: (context, index) => const Padding(
          padding: EdgeInsets.only(bottom: 8),
          child: ShimmerBox(width: double.infinity, height: 140, borderRadius: 20),
        ),
      ),
    );
  }
}

class _ErrorWidget extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorWidget({
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 64,
              color: AppTheme.error.withValues(alpha: 0.7),
            ),
            const SizedBox(height: 16),
            Text(
              'No pudimos cargar tus datos',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }
}
