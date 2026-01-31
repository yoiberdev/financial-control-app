import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/utils/extensions/extensions.dart';
import '../providers/recurring_pattern_providers.dart';

/// Tarjeta de insight para el dashboard de Home
/// Muestra: "Gastos fijos estimados: S/ X,XXX" + "Próximo: [name] en X días"
class RecurringInsightCard extends ConsumerWidget {
  const RecurringInsightCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final monthlyExpense = ref.watch(monthlyRecurringExpenseProvider);
    final nextPattern = ref.watch(nextRecurringProvider);

    // No mostrar si no hay gastos recurrentes
    if (monthlyExpense <= 0) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: colors.tertiaryContainer.withOpacity(0.3),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colors.tertiaryContainer,
        ),
      ),
      child: InkWell(
        onTap: () => context.push(Routes.settingsRecurring),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Icono
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: colors.tertiaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.autorenew_rounded,
                  color: colors.onTertiaryContainer,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              // Contenido
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Gastos fijos estimados',
                      style: textTheme.bodyMedium?.copyWith(
                        color: colors.onTertiaryContainer,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      monthlyExpense.toCurrency(),
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colors.onTertiaryContainer,
                      ),
                    ),
                    if (nextPattern != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        _getNextText(nextPattern.estimatedName,
                            nextPattern.daysUntilNext),
                        style: textTheme.bodySmall?.copyWith(
                          color: colors.onTertiaryContainer.withOpacity(0.8),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              // Chevron
              Icon(
                Icons.chevron_right_rounded,
                color: colors.onTertiaryContainer,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getNextText(String name, int days) {
    final truncatedName =
        name.length > 15 ? '${name.substring(0, 15)}...' : name;
    if (days < 0) {
      return 'Vencido: $truncatedName';
    } else if (days == 0) {
      return 'Hoy: $truncatedName';
    } else if (days == 1) {
      return 'Mañana: $truncatedName';
    } else {
      return 'Próximo: $truncatedName en $days días';
    }
  }
}
