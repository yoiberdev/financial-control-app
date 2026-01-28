enum Frequency {
  daily('DAILY', 'Diario'),
  weekly('WEEKLY', 'Semanal'),
  monthly('MONTHLY', 'Mensual'),
  yearly('YEARLY', 'Anual');

  final String value;
  final String label;
  const Frequency(this.value, this.label);

  static Frequency fromString(String value) {
    return Frequency.values.firstWhere(
      (e) => e.value == value,
      orElse: () => Frequency.monthly,
    );
  }
}

enum BudgetPeriod {
  monthly('MONTHLY', 'Mensual'),
  yearly('YEARLY', 'Anual');

  final String value;
  final String label;
  const BudgetPeriod(this.value, this.label);

  static BudgetPeriod fromString(String value) {
    return BudgetPeriod.values.firstWhere(
      (e) => e.value == value,
      orElse: () => BudgetPeriod.monthly,
    );
  }
}

enum IncomeSource {
  salario('Salario'),
  freelance('Freelance'),
  inversion('Inversión'),
  regalo('Regalo'),
  venta('Venta'),
  otros('Otros');

  final String label;
  const IncomeSource(this.label);

  static IncomeSource fromString(String value) {
    return IncomeSource.values.firstWhere(
      (e) => e.label == value,
      orElse: () => IncomeSource.otros,
    );
  }
}

enum TransactionType {
  deposit('Depósito'),
  withdraw('Retiro');

  final String label;
  const TransactionType(this.label);
}
