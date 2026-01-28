import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:financial_control/core/constants/enums.dart';
import 'package:financial_control/core/utils/formatters.dart';
import 'package:financial_control/shared/widgets/confirm_dialog.dart';
import 'package:financial_control/shared/widgets/loading_widget.dart';
import 'package:financial_control/features/savings/data/models/saving_model.dart';
import 'package:financial_control/features/savings/presentation/providers/saving_provider.dart';

class SavingGoalList extends ConsumerWidget {
  final List<SavingGoal> savings;

  const SavingGoalList({super.key, required this.savings});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (savings.isEmpty) {
      return const EmptyWidget(
        message: 'No hay metas de ahorro',
        icon: LucideIcons.piggyBank,
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: savings.length,
      itemBuilder: (context, index) {
        final saving = savings[index];
        return _SavingGoalItem(
          saving: saving,
          onDeposit: () => _showTransactionModal(context, ref, saving, TransactionType.deposit),
          onWithdraw: () => _showTransactionModal(context, ref, saving, TransactionType.withdraw),
          onDelete: () => _confirmDelete(context, ref, saving),
        );
      },
    );
  }

  Future<void> _showTransactionModal(
    BuildContext context,
    WidgetRef ref,
    SavingGoal saving,
    TransactionType type,
  ) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => _TransactionModal(
        saving: saving,
        type: type,
        onSubmit: (amount) async {
          final newAmount = type == TransactionType.deposit
              ? saving.currentAmount + amount
              : saving.currentAmount - amount;

          final success = await ref.read(savingsProvider.notifier).updateSavingGoal(
            saving.id,
            UpdateSavingGoalDto(currentAmount: newAmount),
          );

          if (context.mounted) {
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(success
                    ? '${type == TransactionType.deposit ? "Depósito" : "Retiro"} realizado'
                    : 'Error en la transacción'),
                backgroundColor: success ? Colors.green : Colors.red,
              ),
            );
          }
        },
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    SavingGoal saving,
  ) async {
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Eliminar Meta de Ahorro',
      message:
          '¿Estás seguro de que deseas eliminar esta meta? Los fondos ahorrados no se perderán del balance global, pero la meta desaparecerá.',
      confirmText: 'Eliminar',
      type: DialogType.danger,
    );

    if (confirmed == true) {
      final success = await ref.read(savingsProvider.notifier).removeSavingGoal(saving.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(success ? 'Meta eliminada' : 'Error al eliminar'),
            backgroundColor: success ? Colors.green : Colors.red,
          ),
        );
      }
    }
  }
}

class _SavingGoalItem extends StatelessWidget {
  final SavingGoal saving;
  final VoidCallback onDeposit;
  final VoidCallback onWithdraw;
  final VoidCallback onDelete;

  const _SavingGoalItem({
    required this.saving,
    required this.onDeposit,
    required this.onWithdraw,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey.shade800.withOpacity(0.5) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? Colors.grey.shade700 : Colors.grey.shade200,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: saving.color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    LucideIcons.piggyBank,
                    color: saving.color,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        saving.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                      if (saving.deadline != null)
                        Text(
                          'Meta: ${Formatters.formatDate(saving.deadline!)}',
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                          ),
                        ),
                    ],
                  ),
                ),
                if (saving.isCompleted)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(LucideIcons.check, size: 14, color: Colors.green),
                        SizedBox(width: 4),
                        Text(
                          '¡Completado!',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.green,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                PopupMenuButton<String>(
                  icon: Icon(
                    LucideIcons.moreVertical,
                    size: 18,
                    color: Colors.grey.shade500,
                  ),
                  onSelected: (value) {
                    if (value == 'delete') onDelete();
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(LucideIcons.trash2, size: 18, color: Colors.red),
                          SizedBox(width: 8),
                          Text('Eliminar', style: TextStyle(color: Colors.red)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Barra de progreso
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: saving.progressDecimal.clamp(0.0, 1.0),
                backgroundColor: isDark ? Colors.grey.shade700 : Colors.grey.shade200,
                color: saving.color,
                minHeight: 10,
              ),
            ),
            const SizedBox(height: 12),

            // Montos
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                RichText(
                  text: TextSpan(
                    style: TextStyle(
                      fontSize: 14,
                      color: isDark ? Colors.grey.shade300 : Colors.grey.shade700,
                    ),
                    children: [
                      TextSpan(
                        text: Formatters.formatCurrency(saving.currentAmount),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: saving.color,
                        ),
                      ),
                      const TextSpan(text: ' de '),
                      TextSpan(
                        text: Formatters.formatCurrency(saving.targetAmount),
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: saving.color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${saving.progress.toStringAsFixed(0)}%',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: saving.color,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Botones
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onDeposit,
                    icon: const Icon(LucideIcons.plus, size: 16),
                    label: const Text('Añadir'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.green,
                      side: const BorderSide(color: Colors.green),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: saving.currentAmount > 0 ? onWithdraw : null,
                    icon: const Icon(LucideIcons.minus, size: 16),
                    label: const Text('Retirar'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.orange,
                      side: BorderSide(
                        color: saving.currentAmount > 0 
                            ? Colors.orange 
                            : Colors.grey.shade400,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TransactionModal extends StatefulWidget {
  final SavingGoal saving;
  final TransactionType type;
  final Future<void> Function(double amount) onSubmit;

  const _TransactionModal({
    required this.saving,
    required this.type,
    required this.onSubmit,
  });

  @override
  State<_TransactionModal> createState() => _TransactionModalState();
}

class _TransactionModalState extends State<_TransactionModal> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    await widget.onSubmit(double.parse(_amountController.text));
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final isDeposit = widget.type == TransactionType.deposit;
    final maxWithdraw = widget.saving.currentAmount;

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            
            Text(
              isDeposit ? 'Añadir fondos' : 'Retirar fondos',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              widget.saving.title,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 20),

            TextFormField(
              controller: _amountController,
              decoration: InputDecoration(
                labelText: 'Monto',
                hintText: '0.00',
                prefixIcon: const Icon(LucideIcons.dollarSign),
                suffixText: !isDeposit ? 'Max: ${Formatters.formatCurrency(maxWithdraw)}' : null,
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
              ],
              autofocus: true,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Ingresa un monto';
                }
                final amount = double.tryParse(value);
                if (amount == null || amount <= 0) {
                  return 'Monto inválido';
                }
                if (!isDeposit && amount > maxWithdraw) {
                  return 'No puedes retirar más de ${Formatters.formatCurrency(maxWithdraw)}';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: isDeposit ? Colors.green : Colors.orange,
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(isDeposit ? 'Depositar' : 'Retirar'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
