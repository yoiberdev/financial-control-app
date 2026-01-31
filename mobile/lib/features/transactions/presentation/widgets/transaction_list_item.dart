import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/extensions/extensions.dart';
import '../../domain/entities/transaction.dart';

/// Widget para mostrar un item de transacción en una lista
class TransactionListItem extends StatelessWidget {
  final Transaction transaction;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  const TransactionListItem({
    super.key,
    required this.transaction,
    this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isExpense = transaction.type.isExpense;
    final amountColor = isExpense ? AppTheme.error : AppTheme.success;
    final amountPrefix = isExpense ? '-' : '+';

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              // Icono de categoría
              _CategoryIcon(
                categoryId: transaction.categoryId,
                isExpense: isExpense,
              ),
              const SizedBox(width: 12),

              // Descripción y fecha
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      transaction.description,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Text(
                          transaction.date.relativeFormat,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                        ),
                        if (transaction.isRecurring) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryColor.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.repeat_rounded,
                                  size: 12,
                                  color: AppTheme.primaryColor,
                                ),
                                const SizedBox(width: 2),
                                Text(
                                  'Recurrente',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: AppTheme.primaryColor,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              // Monto + categoría
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '$amountPrefix${transaction.amount.toCurrency()}',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: amountColor,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    transaction.categoryId.capitalize,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Icono de categoría con color
class _CategoryIcon extends StatelessWidget {
  final String categoryId;
  final bool isExpense;

  const _CategoryIcon({
    required this.categoryId,
    required this.isExpense,
  });

  @override
  Widget build(BuildContext context) {
    // Obtener icono y color basado en categoryId
    final iconData = _getCategoryIcon(categoryId);
    final color = _getCategoryColor(categoryId);

    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        iconData,
        color: color,
        size: 22,
      ),
    );
  }

  IconData _getCategoryIcon(String categoryId) {
    // Mapa de iconos por categoría (ejemplo)
    final icons = {
      'food': Icons.restaurant_rounded,
      'comida': Icons.restaurant_rounded,
      'transport': Icons.directions_car_rounded,
      'transporte': Icons.directions_car_rounded,
      'home': Icons.home_rounded,
      'casa': Icons.home_rounded,
      'entertainment': Icons.sports_esports_rounded,
      'entretenimiento': Icons.sports_esports_rounded,
      'health': Icons.medical_services_rounded,
      'salud': Icons.medical_services_rounded,
      'shopping': Icons.shopping_bag_rounded,
      'compras': Icons.shopping_bag_rounded,
      'subscriptions': Icons.subscriptions_rounded,
      'suscripciones': Icons.subscriptions_rounded,
      'clothing': Icons.checkroom_rounded,
      'ropa': Icons.checkroom_rounded,
      'salary': Icons.work_rounded,
      'salario': Icons.work_rounded,
      'freelance': Icons.laptop_rounded,
      'investment': Icons.trending_up_rounded,
      'inversiones': Icons.trending_up_rounded,
      'services': Icons.receipt_long_rounded,
      'servicios': Icons.receipt_long_rounded,
    };

    return icons[categoryId.toLowerCase()] ?? Icons.category_rounded;
  }

  Color _getCategoryColor(String categoryId) {
    // Generar color consistente basado en el hash del categoryId
    final hash = categoryId.hashCode.abs();
    return AppTheme.categoryColors[hash % AppTheme.categoryColors.length];
  }
}

/// Widget para el encabezado de un grupo de fecha
class TransactionDateHeader extends StatelessWidget {
  final DateTime date;
  final double totalAmount;

  const TransactionDateHeader({
    super.key,
    required this.date,
    this.totalAmount = 0,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            date.relativeFormat.toUpperCase(),
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colors.onSurfaceVariant,
                ),
          ),
          if (totalAmount != 0)
            Text(
              totalAmount > 0
                  ? '+${totalAmount.toCurrency()}'
                  : '-${totalAmount.abs().toCurrency()}',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: totalAmount > 0 ? AppTheme.success : AppTheme.error,
                  ),
            ),
        ],
      ),
    );
  }
}

/// Widget para item de transacción con swipe actions
class SwipeableTransactionItem extends StatelessWidget {
  final Transaction transaction;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;
  final VoidCallback? onEdit;

  const SwipeableTransactionItem({
    super.key,
    required this.transaction,
    this.onTap,
    this.onDelete,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Dismissible(
        key: Key(transaction.id),
        direction: DismissDirection.horizontal,
        confirmDismiss: (direction) async {
          if (direction == DismissDirection.endToStart) {
            // Swipe left: eliminar
            return await _showDeleteConfirmation(context);
          } else {
            // Swipe right: editar
            onEdit?.call();
            return false;
          }
        },
        onDismissed: (direction) {
          if (direction == DismissDirection.endToStart) {
            onDelete?.call();
          }
        },
        background: Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: BoxDecoration(
            color: AppTheme.primaryColor,
            borderRadius: BorderRadius.circular(20),
          ),
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.only(left: 20),
          child: const Icon(
            Icons.edit_rounded,
            color: Colors.white,
          ),
        ),
        secondaryBackground: Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: BoxDecoration(
            color: AppTheme.error,
            borderRadius: BorderRadius.circular(20),
          ),
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20),
          child: const Icon(
            Icons.delete_rounded,
            color: Colors.white,
          ),
        ),
        child: TransactionListItem(
          transaction: transaction,
          onTap: onTap,
        ),
      ),
    );
  }

  Future<bool> _showDeleteConfirmation(BuildContext context) async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Eliminar transacción'),
            content: Text(
              '¿Estás seguro de que deseas eliminar "${transaction.description}"?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Cancelar'),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: TextButton.styleFrom(
                  foregroundColor: AppTheme.error,
                ),
                child: const Text('Eliminar'),
              ),
            ],
          ),
        ) ??
        false;
  }
}
