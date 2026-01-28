import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:financial_control/core/utils/formatters.dart';
import 'package:financial_control/shared/widgets/confirm_dialog.dart';
import 'package:financial_control/shared/widgets/loading_widget.dart';
import 'package:financial_control/features/incomes/data/models/income_model.dart';
import 'package:financial_control/features/incomes/presentation/providers/income_provider.dart';

class IncomeList extends ConsumerWidget {
  final List<Income> incomes;

  const IncomeList({super.key, required this.incomes});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (incomes.isEmpty) {
      return const EmptyWidget(
        message: 'No hay ingresos registrados',
        icon: LucideIcons.wallet,
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: incomes.length,
      itemBuilder: (context, index) {
        final income = incomes[index];
        return _IncomeItem(
          income: income,
          onDelete: () => _confirmDelete(context, ref, income),
        );
      },
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    Income income,
  ) async {
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Eliminar Ingreso',
      message: '¿Estás seguro de que deseas eliminar este ingreso?',
      confirmText: 'Eliminar',
      type: DialogType.danger,
    );

    if (confirmed == true) {
      final success = await ref.read(incomesProvider.notifier).removeIncome(income.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(success ? 'Ingreso eliminado' : 'Error al eliminar'),
            backgroundColor: success ? Colors.green : Colors.red,
          ),
        );
      }
    }
  }
}

class _IncomeItem extends StatelessWidget {
  final Income income;
  final VoidCallback onDelete;

  const _IncomeItem({
    required this.income,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey.shade800.withOpacity(0.5) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? Colors.grey.shade700 : Colors.grey.shade200,
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: Colors.green.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(
            LucideIcons.trendingUp,
            color: Colors.green,
            size: 20,
          ),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                income.title,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (income.isRecurring)
              Container(
                margin: const EdgeInsets.only(left: 8),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.purple.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      LucideIcons.repeat,
                      size: 12,
                      color: Colors.purple,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      income.frequency?.label ?? '',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.purple,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  income.source,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.blue,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                Formatters.formatDate(income.date),
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? Colors.grey.shade500 : Colors.grey.shade500,
                ),
              ),
            ],
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '+${Formatters.formatCurrency(income.amount)}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: Colors.green,
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              icon: Icon(
                LucideIcons.trash2,
                size: 18,
                color: Colors.grey.shade500,
              ),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}
