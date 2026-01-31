import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/recurring_pattern.dart';
import '../providers/recurring_pattern_providers.dart';
import '../widgets/recurring_pattern_card.dart';

/// Pantalla de gestión de gastos recurrentes detectados
class RecurringManagerScreen extends ConsumerWidget {
  const RecurringManagerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    final patternsAsync = ref.watch(recurringPatternsProvider);
    final notifierState = ref.watch(recurringPatternNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gastos Recurrentes'),
        centerTitle: true,
      ),
      body: patternsAsync.when(
        loading: () => _buildShimmerLoading(context),
        error: (error, _) => _buildErrorState(context, error.toString()),
        data: (result) => result.fold(
          (failure) => _buildErrorState(context, failure.message),
          (patterns) => patterns.isEmpty
              ? _buildEmptyState(context, ref)
              : _buildPatternsList(context, ref, patterns),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: notifierState.isDetecting
            ? null
            : () => ref.read(recurringPatternNotifierProvider.notifier).detect(),
        icon: notifierState.isDetecting
            ? SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: colors.onPrimaryContainer,
                ),
              )
            : const Icon(Icons.search_rounded),
        label: Text(notifierState.isDetecting ? 'Detectando...' : 'Detectar'),
      ),
    );
  }

  Widget _buildPatternsList(
    BuildContext context,
    WidgetRef ref,
    List<RecurringPattern> patterns,
  ) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final monthlyExpense = ref.watch(monthlyRecurringExpenseProvider);
    final monthlyIncome = ref.watch(monthlyRecurringIncomeProvider);

    return ListView(
      padding: const EdgeInsets.only(top: 8, bottom: 88),
      children: [
        // ── Resumen mensual ──
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: colors.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Resumen mensual',
                style: textTheme.titleSmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _SummaryItem(
                      label: 'Gastos fijos',
                      amount: monthlyExpense,
                      isExpense: true,
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 40,
                    color: colors.outlineVariant,
                  ),
                  Expanded(
                    child: _SummaryItem(
                      label: 'Ingresos fijos',
                      amount: monthlyIncome,
                      isExpense: false,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 8),

        // ── Lista de patterns ──
        ...patterns.map(
          (pattern) => RecurringPatternCard(
            pattern: pattern,
            onToggle: () => ref
                .read(recurringPatternNotifierProvider.notifier)
                .toggle(pattern.id),
            onDismiss: () => _confirmDismiss(context, ref, pattern),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: colors.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(50),
              ),
              child: Icon(
                Icons.autorenew_rounded,
                size: 48,
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Sin gastos recurrentes',
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Pulsa "Detectar" para analizar tus transacciones y encontrar patrones recurrentes automáticamente.',
              style: textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () =>
                  ref.read(recurringPatternNotifierProvider.notifier).detect(),
              icon: const Icon(Icons.search_rounded),
              label: const Text('Detectar patrones'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShimmerLoading(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 5,
      itemBuilder: (context, index) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        height: 120,
        decoration: BoxDecoration(
          color: colors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Center(
          child: CircularProgressIndicator(),
        ),
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, String message) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 64,
              color: colors.error,
            ),
            const SizedBox(height: 16),
            Text(
              'Error al cargar',
              style: textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDismiss(
    BuildContext context,
    WidgetRef ref,
    RecurringPattern pattern,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ocultar patrón'),
        content: Text(
          '¿Deseas ocultar "${pattern.estimatedName}"? No aparecerá en la lista ni en las estimaciones.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              ref
                  .read(recurringPatternNotifierProvider.notifier)
                  .dismiss(pattern.id);
            },
            child: const Text('Ocultar'),
          ),
        ],
      ),
    );
  }
}

/// Widget privado para items del resumen
class _SummaryItem extends StatelessWidget {
  final String label;
  final double amount;
  final bool isExpense;

  const _SummaryItem({
    required this.label,
    required this.amount,
    required this.isExpense,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      children: [
        Text(
          label,
          style: textTheme.bodySmall?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'S/ ${amount.toStringAsFixed(0)}',
          style: textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: isExpense ? colors.error : colors.primary,
          ),
        ),
      ],
    );
  }
}
