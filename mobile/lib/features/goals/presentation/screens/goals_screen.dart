import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/extensions/extensions.dart';
import '../../../../shared/widgets/shimmer_box.dart';
import '../../domain/entities/goal.dart';
import '../providers/goals_provider.dart';
import '../widgets/goal_card.dart';
import '../widgets/goal_progress_bar.dart';
import '../widgets/deposit_sheet.dart';
import 'create_goal_sheet.dart';

/// Pantalla principal de metas de ahorro
class GoalsScreen extends ConsumerStatefulWidget {
  const GoalsScreen({super.key});

  @override
  ConsumerState<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends ConsumerState<GoalsScreen> {
  @override
  Widget build(BuildContext context) {
    final goalsAsync = ref.watch(goalsProvider);
    final summaryAsync = ref.watch(goalsSummaryProvider);

    // Listener para feedback de operaciones CRUD
    ref.listen<GoalState>(goalNotifierProvider, (prev, next) {
      if (!mounted) return;
      if (next.errorMessage != null && next.errorMessage != prev?.errorMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.errorMessage!),
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppTheme.error,
          ),
        );
        ref.read(goalNotifierProvider.notifier).clearError();
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Metas'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            onPressed: _showCreateGoal,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(goalsProvider);
          ref.invalidate(goalsSummaryProvider);
          await Future.delayed(const Duration(milliseconds: 500));
        },
        child: CustomScrollView(
          slivers: [
            // Header con resumen total
            SliverToBoxAdapter(
              child: summaryAsync.when(
                data: (result) => result.fold(
                  (failure) => const SizedBox.shrink(),
                  (summary) => _SummaryHeader(summary: summary),
                ),
                loading: () => const _SummaryHeaderSkeleton(),
                error: (_, __) => const SizedBox.shrink(),
              ),
            ),

            // Lista de metas
            goalsAsync.when(
              data: (result) => result.fold(
                (failure) => SliverFillRemaining(
                  child: _ErrorWidget(
                    message: failure.displayMessage,
                    onRetry: () => ref.invalidate(goalsProvider),
                  ),
                ),
                (goals) => goals.isEmpty
                    ? SliverFillRemaining(
                        child: _EmptyState(onCreateFirst: _showCreateGoal),
                      )
                    : SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) => GoalCard(
                            goal: goals[index],
                            onTap: () => _showGoalDetail(goals[index]),
                            onDeposit: goals[index].hasReachedTarget
                                ? null
                                : () => _showDeposit(goals[index]),
                            onWithdraw: goals[index].currentAmount > 0
                                ? () => _showWithdraw(goals[index])
                                : null,
                          ),
                          childCount: goals.length,
                        ),
                      ),
              ),
              loading: () => const SliverFillRemaining(
                child: _LoadingState(),
              ),
              error: (error, _) => SliverFillRemaining(
                child: _ErrorWidget(
                  message: error.toString(),
                  onRetry: () => ref.invalidate(goalsProvider),
                ),
              ),
            ),

            // Espacio al final para el FAB
            const SliverToBoxAdapter(
              child: SizedBox(height: 80),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
        foregroundColor: Theme.of(context).colorScheme.onSecondaryContainer,
        onPressed: _showCreateGoal,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Nueva Meta'),
      ),
    );
  }

  void _showCreateGoal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const CreateGoalSheet(),
    );
  }

  void _showDeposit(Goal goal) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DepositSheet(
        goal: goal,
        type: DepositSheetType.deposit,
      ),
    );
  }

  void _showWithdraw(Goal goal) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DepositSheet(
        goal: goal,
        type: DepositSheetType.withdraw,
      ),
    );
  }

  void _showGoalDetail(Goal goal) {
    // TODO: Navegar a pantalla de detalle
  }
}

/// Header con resumen de todas las metas
class _SummaryHeader extends StatelessWidget {
  final GoalsSummary summary;

  const _SummaryHeader({required this.summary});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Total Ahorrado',
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    summary.totalSaved.toCurrency(),
                    style: TextStyle(
                      color: colors.onSurface,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              GoalCircularProgress(
                progress: summary.overallProgress,
                size: 70,
                strokeWidth: 6,
                color: AppTheme.primaryColor,
                backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.15),
                child: Text(
                  '${summary.overallProgressPercent}%',
                  style: const TextStyle(
                    color: AppTheme.primaryColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _SummaryItem(
                label: 'Objetivo',
                value: summary.totalTarget.toCurrency(),
              ),
              _SummaryItem(
                label: 'Metas activas',
                value: '${summary.activeGoals}',
              ),
              _SummaryItem(
                label: 'Completadas',
                value: '${summary.completedGoals}',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  final String label;
  final String value;

  const _SummaryItem({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            color: colors.onSurface,
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: colors.onSurfaceVariant,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}

class _SummaryHeaderSkeleton extends StatelessWidget {
  const _SummaryHeaderSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(16),
      child: ShimmerBox(width: double.infinity, height: 160, borderRadius: 20),
    );
  }
}

/// Estado vacío
class _EmptyState extends StatelessWidget {
  final VoidCallback? onCreateFirst;

  const _EmptyState({this.onCreateFirst});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.savings_rounded,
              size: 80,
              color: AppTheme.textSecondaryLight.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'Sin metas de ahorro',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppTheme.textSecondaryLight,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Crea tu primera meta para comenzar\na ahorrar hacia tus objetivos',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.textSecondaryLight,
                  ),
            ),
            if (onCreateFirst != null) ...[
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: onCreateFirst,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Crear primera meta'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Estado de carga con shimmer animado
class _LoadingState extends StatelessWidget {
  const _LoadingState();

  @override
  Widget build(BuildContext context) {
    return ShimmerGroup(
      child: ListView.builder(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: 3,
        itemBuilder: (context, index) => Card(
          margin: const EdgeInsets.only(bottom: 16),
          child: Container(
            height: 180,
            padding: const EdgeInsets.all(16),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ShimmerPlaceholder(width: 48, height: 48, borderRadius: 12),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ShimmerPlaceholder(width: 120, height: 16),
                          SizedBox(height: 4),
                          ShimmerPlaceholder(width: 80, height: 12),
                        ],
                      ),
                    ),
                  ],
                ),
                Spacer(),
                ShimmerPlaceholder(width: double.infinity, height: 10, borderRadius: 5),
                SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ShimmerPlaceholder(width: 80, height: 20),
                    ShimmerPlaceholder(width: 60, height: 20),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Widget de error
class _ErrorWidget extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorWidget({
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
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
              'No pudimos cargar tus metas',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.textSecondaryLight,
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
