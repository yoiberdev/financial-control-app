import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:financial_control/core/constants/enums.dart';
import 'package:financial_control/features/incomes/data/models/income_model.dart';
import 'package:financial_control/features/incomes/presentation/providers/income_provider.dart';

class IncomeForm extends ConsumerStatefulWidget {
  const IncomeForm({super.key});

  @override
  ConsumerState<IncomeForm> createState() => _IncomeFormState();
}

class _IncomeFormState extends ConsumerState<IncomeForm> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  
  String _selectedSource = IncomeSource.salario.label;
  DateTime _selectedDate = DateTime.now();
  bool _isRecurring = false;
  Frequency _frequency = Frequency.monthly;
  bool _isExpanded = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final dto = CreateIncomeDto(
      title: _titleController.text.trim(),
      amount: double.parse(_amountController.text),
      source: _selectedSource,
      date: _selectedDate,
      isRecurring: _isRecurring,
      frequency: _isRecurring ? _frequency : null,
    );

    final success = await ref.read(incomesProvider.notifier).addIncome(dto);

    setState(() => _isLoading = false);

    if (success && mounted) {
      _resetForm();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ingreso registrado correctamente'),
          backgroundColor: Colors.green,
        ),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Error al registrar el ingreso'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _resetForm() {
    _titleController.clear();
    _amountController.clear();
    setState(() {
      _selectedSource = IncomeSource.salario.label;
      _selectedDate = DateTime.now();
      _isRecurring = false;
      _frequency = Frequency.monthly;
      _isExpanded = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          // Header colapsable
          InkWell(
            onTap: () => setState(() => _isExpanded = !_isExpanded),
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      LucideIcons.plusCircle,
                      color: Colors.green,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Nuevo Ingreso',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Icon(
                    _isExpanded ? LucideIcons.chevronUp : LucideIcons.chevronDown,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
          
          // Formulario expandible
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    const Divider(),
                    const SizedBox(height: 8),
                    
                    // Título
                    TextFormField(
                      controller: _titleController,
                      decoration: const InputDecoration(
                        labelText: 'Descripción',
                        hintText: 'Ej: Salario, Bono...',
                        prefixIcon: Icon(LucideIcons.pencil),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Ingresa una descripción';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    
                    // Monto y Fuente
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _amountController,
                            decoration: const InputDecoration(
                              labelText: 'Monto',
                              hintText: '0.00',
                              prefixIcon: Icon(LucideIcons.dollarSign),
                            ),
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                            ],
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Ingresa el monto';
                              }
                              final amount = double.tryParse(value);
                              if (amount == null || amount <= 0) {
                                return 'Monto inválido';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: _selectedSource,
                            decoration: const InputDecoration(
                              labelText: 'Fuente',
                              prefixIcon: Icon(LucideIcons.briefcase),
                            ),
                            items: IncomeSource.values.map((source) {
                              return DropdownMenuItem(
                                value: source.label,
                                child: Text(source.label),
                              );
                            }).toList(),
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => _selectedSource = value);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    
                    // Fecha
                    InkWell(
                      onTap: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: _selectedDate,
                          firstDate: DateTime(2020),
                          lastDate: DateTime.now().add(const Duration(days: 365)),
                        );
                        if (date != null) {
                          setState(() => _selectedDate = date);
                        }
                      },
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Fecha',
                          prefixIcon: Icon(LucideIcons.calendar),
                        ),
                        child: Text(
                          '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    // Recurrente
                    SwitchListTile(
                      title: const Text('Ingreso recurrente'),
                      subtitle: const Text('Se repetirá automáticamente'),
                      value: _isRecurring,
                      onChanged: (value) {
                        setState(() => _isRecurring = value);
                      },
                      contentPadding: EdgeInsets.zero,
                    ),
                    
                    // Frecuencia
                    if (_isRecurring) ...[
                      const SizedBox(height: 8),
                      DropdownButtonFormField<Frequency>(
                        value: _frequency,
                        decoration: const InputDecoration(
                          labelText: 'Frecuencia',
                          prefixIcon: Icon(LucideIcons.repeat),
                        ),
                        items: Frequency.values.map((freq) {
                          return DropdownMenuItem(
                            value: freq,
                            child: Text(freq.label),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _frequency = value);
                          }
                        },
                      ),
                    ],
                    
                    const SizedBox(height: 20),
                    
                    // Botón submit
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green.shade600,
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
                            : const Text('Registrar Ingreso'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            crossFadeState: _isExpanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 200),
          ),
        ],
      ),
    );
  }
}
