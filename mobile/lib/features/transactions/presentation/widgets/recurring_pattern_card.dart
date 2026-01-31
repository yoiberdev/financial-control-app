import 'package:flutter/material.dart';

import '../../../../core/utils/extensions/extensions.dart';
import '../../domain/entities/recurring_pattern.dart';
import '../../domain/entities/transaction.dart';

/// Card de patrón recurrente — bloque financiero tipo presupuesto
class RecurringPatternCard extends StatelessWidget {
  final RecurringPattern pattern;
  final VoidCallback? onToggle;
  final VoidCallback? onDismiss;
  final VoidCallback? onTap;

  const RecurringPatternCard({
    super.key,
    required this.pattern,
    this.onToggle,
    this.onDismiss,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    // Colores según tipo (gasto = error tones, ingreso = primary tones)
    final isExpense = pattern.type == TransactionType.expense;
    final containerColor = isExpense
        ? colors.errorContainer.withOpacity(0.5)
        : colors.primaryContainer.withOpacity(0.5);
    final onContainerColor =
        isExpense ? colors.onErrorContainer : colors.onPrimaryContainer;
    final amountColor = isExpense ? colors.error : colors.primary;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: pattern.isActive
              ? colors.outlineVariant
              : colors.outlineVariant.withOpacity(0.5),
        ),
      ),
      child: Opacity(
        opacity: pattern.isActive ? 1.0 : 0.6,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Header: icon + name + toggle + menu ──
                Row(
                  children: [
                    // Icono de categoría
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: containerColor,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        isExpense
                            ? Icons.arrow_circle_down_rounded
                            : Icons.arrow_circle_up_rounded,
                        color: onContainerColor,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Nombre y frecuencia
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            pattern.estimatedName,
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              // Chip de frecuencia
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: colors.surfaceContainerHighest,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  pattern.detectedFrequency.displayName,
                                  style: textTheme.labelSmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              // Próxima fecha
                              Text(
                                _getNextDateText(),
                                style: textTheme.bodySmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    // Toggle switch
                    if (onToggle != null)
                      Switch(
                        value: pattern.isActive,
                        onChanged: (_) => onToggle?.call(),
                      ),
                    // Popup menu
                    if (onDismiss != null)
                      PopupMenuButton<String>(
                        icon: Icon(
                          Icons.more_vert,
                          color: colors.onSurfaceVariant,
                        ),
                        onSelected: (value) {
                          if (value == 'dismiss') {
                            onDismiss?.call();
                          }
                        },
                        itemBuilder: (context) => [
                          const PopupMenuItem(
                            value: 'dismiss',
                            child: Row(
                              children: [
                                Icon(Icons.visibility_off, size: 20),
                                SizedBox(width: 8),
                                Text('No mostrar más'),
                              ],
                            ),
                          ),
                        ],
                      ),
                  ],
                ),

                const SizedBox(height: 16),

                // ── Monto grande ──
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      pattern.averageAmount.toCurrency(),
                      style: textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: amountColor,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '/ ${pattern.detectedFrequency.displayName.toLowerCase()}',
                      style: textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                // ── Footer: occurrences count ──
                Row(
                  children: [
                    Icon(
                      Icons.history_rounded,
                      size: 14,
                      color: colors.onSurfaceVariant,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${pattern.occurrenceCount} ocurrencias detectadas',
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _getNextDateText() {
    final days = pattern.daysUntilNext;
    if (days < 0) {
      return 'Vencido hace ${-days} días';
    } else if (days == 0) {
      return 'Hoy';
    } else if (days == 1) {
      return 'Mañana';
    } else if (days < 7) {
      return 'En $days días';
    } else {
      return 'En ${(days / 7).round()} sem';
    }
  }
}
