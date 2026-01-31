import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/usecases/create_transaction.dart';
import '../../domain/usecases/update_transaction.dart';
import '../providers/transaction_providers.dart';

/// Bottom sheet para agregar/editar transacciones rápidamente
class QuickAddSheet extends ConsumerStatefulWidget {
  final Transaction? transaction;

  const QuickAddSheet({
    super.key,
    this.transaction,
  });

  @override
  ConsumerState<QuickAddSheet> createState() => _QuickAddSheetState();
}

class _QuickAddSheetState extends ConsumerState<QuickAddSheet> {
  late TransactionType _type;
  late TextEditingController _amountController;
  late TextEditingController _descriptionController;
  late TextEditingController _notesController;
  String _selectedCategoryId = 'food';
  DateTime _selectedDate = DateTime.now();
  bool _isRecurring = false;
  RecurrenceFrequency _recurrenceFrequency = RecurrenceFrequency.monthly;

  bool get isEditing => widget.transaction != null;

  @override
  void initState() {
    super.initState();
    final t = widget.transaction;
    _type = t?.type ?? TransactionType.expense;
    _amountController = TextEditingController(
      text: t?.amount.toStringAsFixed(2) ?? '',
    );
    _descriptionController = TextEditingController(text: t?.description ?? '');
    _notesController = TextEditingController(text: t?.notes ?? '');
    _selectedCategoryId = t?.categoryId ?? 'food';
    _selectedDate = t?.date ?? DateTime.now();
    _isRecurring = t?.isRecurring ?? false;
    _recurrenceFrequency = t?.recurrenceFrequency ?? RecurrenceFrequency.monthly;
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).viewInsets.bottom;
    final state = ref.watch(transactionNotifierProvider);

    final colors = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.only(bottom: bottomPadding),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: colors.outlineVariant,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Título
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isEditing ? 'Editar movimiento' : 'Nuevo movimiento',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Selector de tipo (Gasto/Ingreso)
              _TypeSelector(
                selectedType: _type,
                onTypeChanged: (type) => setState(() => _type = type),
              ),
              const SizedBox(height: 20),

              // Monto sobre superficie clara
              Container(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: _AmountInput(
                  controller: _amountController,
                  isExpense: _type.isExpense,
                ),
              ),
              const SizedBox(height: 16),

              // Descripción
              TextField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Descripción',
                  hintText: 'Ej: Supermercado, Uber...',
                  prefixIcon: Icon(Icons.edit_rounded),
                ),
                textCapitalization: TextCapitalization.sentences,
              ),
              const SizedBox(height: 16),

              // Categorías
              Text(
                'Categoría',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 8),
              _CategoryGrid(
                selectedId: _selectedCategoryId,
                isExpense: _type.isExpense,
                onCategorySelected: (id) => setState(() => _selectedCategoryId = id),
              ),
              const SizedBox(height: 16),

              // Notas (opcional)
              TextField(
                controller: _notesController,
                decoration: InputDecoration(
                  labelText: 'Notas (opcional)',
                  hintText: 'Agregar detalles...',
                  prefixIcon: const Icon(Icons.notes_rounded),
                  filled: true,
                  fillColor: Theme.of(context).colorScheme.surfaceContainerLow,
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 16),

              // Recurrente
              SwitchListTile(
                title: const Text('Hacer recurrente'),
                subtitle: _isRecurring
                    ? Text(_recurrenceFrequency.displayName)
                    : null,
                value: _isRecurring,
                onChanged: (value) {
                  setState(() => _isRecurring = value);
                  if (value) _showRecurrenceOptions();
                },
                contentPadding: EdgeInsets.zero,
              ),
              const SizedBox(height: 24),

              // Botón guardar
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: state.isLoading ? null : _save,
                  child: state.isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(isEditing ? 'ACTUALIZAR' : 'GUARDAR'),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  void _showRecurrenceOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: RecurrenceFrequency.values.map((freq) {
            return ListTile(
              title: Text(freq.displayName),
              trailing: _recurrenceFrequency == freq
                  ? const Icon(Icons.check, color: AppTheme.primaryColor)
                  : null,
              onTap: () {
                setState(() => _recurrenceFrequency = freq);
                Navigator.pop(context);
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  Future<void> _save() async {
    final amount = double.tryParse(_amountController.text.replaceAll(',', '.'));
    if (amount == null || amount <= 0) {
      _showError('Ingresa un monto válido');
      return;
    }

    final description = _descriptionController.text.trim();
    if (description.isEmpty) {
      _showError('Ingresa una descripción');
      return;
    }

    final notifier = ref.read(transactionNotifierProvider.notifier);
    bool success;

    if (isEditing) {
      success = await notifier.update(UpdateTransactionParams(
        id: widget.transaction!.id,
        type: _type,
        amount: amount,
        description: description,
        categoryId: _selectedCategoryId,
        date: _selectedDate,
        isRecurring: _isRecurring,
        recurrenceFrequency: _isRecurring ? _recurrenceFrequency : null,
        notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
      ));
    } else {
      success = await notifier.create(CreateTransactionParams(
        type: _type,
        amount: amount,
        description: description,
        categoryId: _selectedCategoryId,
        date: _selectedDate,
        isRecurring: _isRecurring,
        recurrenceFrequency: _isRecurring ? _recurrenceFrequency : null,
        notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
      ));
    }

    if (success && mounted) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isEditing ? 'Transacción actualizada' : 'Transacción registrada'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.error,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

/// Selector de tipo de transacción
class _TypeSelector extends StatelessWidget {
  final TransactionType selectedType;
  final ValueChanged<TransactionType> onTypeChanged;

  const _TypeSelector({
    required this.selectedType,
    required this.onTypeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _TypeButton(
            label: 'GASTO',
            icon: Icons.arrow_downward_rounded,
            color: AppTheme.error,
            isSelected: selectedType.isExpense,
            onTap: () => onTypeChanged(TransactionType.expense),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _TypeButton(
            label: 'INGRESO',
            icon: Icons.arrow_upward_rounded,
            color: AppTheme.success,
            isSelected: selectedType.isIncome,
            onTap: () => onTypeChanged(TransactionType.income),
          ),
        ),
      ],
    );
  }
}

class _TypeButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  const _TypeButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.15) : colors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? color : Colors.transparent,
            width: 2,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isSelected ? color : colors.onSurfaceVariant,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? color : colors.onSurfaceVariant,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Input de monto
class _AmountInput extends StatelessWidget {
  final TextEditingController controller;
  final bool isExpense;

  const _AmountInput({
    required this.controller,
    required this.isExpense,
  });

  @override
  Widget build(BuildContext context) {
    final color = isExpense ? AppTheme.error : AppTheme.success;

    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'[\d.,]')),
      ],
      style: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.bold,
        color: color,
      ),
      textAlign: TextAlign.center,
      decoration: InputDecoration(
        prefixText: '\$ ',
        prefixStyle: TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: color,
        ),
        hintText: '0.00',
        hintStyle: TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: color.withValues(alpha: 0.3),
        ),
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        filled: false,
      ),
    );
  }
}

/// Grid de categorías
class _CategoryGrid extends StatelessWidget {
  final String selectedId;
  final bool isExpense;
  final ValueChanged<String> onCategorySelected;

  const _CategoryGrid({
    required this.selectedId,
    required this.isExpense,
    required this.onCategorySelected,
  });

  @override
  Widget build(BuildContext context) {
    final categories = isExpense ? _expenseCategories : _incomeCategories;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: categories.map((cat) {
        final isSelected = selectedId == cat['id'];
        return _CategoryChip(
          id: cat['id']!,
          label: cat['label']!,
          icon: _getCategoryIcon(cat['id']!),
          isSelected: isSelected,
          onTap: () => onCategorySelected(cat['id']!),
        );
      }).toList(),
    );
  }

  IconData _getCategoryIcon(String id) {
    final icons = {
      'food': Icons.restaurant_rounded,
      'transport': Icons.directions_car_rounded,
      'home': Icons.home_rounded,
      'entertainment': Icons.sports_esports_rounded,
      'health': Icons.medical_services_rounded,
      'shopping': Icons.shopping_bag_rounded,
      'subscriptions': Icons.subscriptions_rounded,
      'clothing': Icons.checkroom_rounded,
      'salary': Icons.work_rounded,
      'freelance': Icons.laptop_rounded,
      'investment': Icons.trending_up_rounded,
      'other': Icons.more_horiz_rounded,
    };
    return icons[id] ?? Icons.category_rounded;
  }

  static const _expenseCategories = [
    {'id': 'food', 'label': 'Comida'},
    {'id': 'transport', 'label': 'Transporte'},
    {'id': 'home', 'label': 'Casa'},
    {'id': 'entertainment', 'label': 'Ocio'},
    {'id': 'health', 'label': 'Salud'},
    {'id': 'shopping', 'label': 'Compras'},
    {'id': 'subscriptions', 'label': 'Suscripciones'},
    {'id': 'other', 'label': 'Otro'},
  ];

  static const _incomeCategories = [
    {'id': 'salary', 'label': 'Salario'},
    {'id': 'freelance', 'label': 'Freelance'},
    {'id': 'investment', 'label': 'Inversiones'},
    {'id': 'other', 'label': 'Otro'},
  ];
}

class _CategoryChip extends StatelessWidget {
  final String id;
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.id,
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final color = AppTheme.categoryColors[id.hashCode.abs() % AppTheme.categoryColors.length];

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.15) : colors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? color : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: isSelected ? color : colors.onSurfaceVariant),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? color : colors.onSurface,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
