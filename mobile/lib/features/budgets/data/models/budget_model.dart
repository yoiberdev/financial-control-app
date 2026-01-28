import 'package:equatable/equatable.dart';
import 'package:financial_control/core/constants/enums.dart';

class Budget extends Equatable {
  final String id;
  final String category;
  final double amount;
  final BudgetPeriod period;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Budget({
    required this.id,
    required this.category,
    required this.amount,
    this.period = BudgetPeriod.monthly,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Budget.fromJson(Map<String, dynamic> json) {
    return Budget(
      id: json['id'] ?? '',
      category: json['category'] ?? '',
      amount: double.tryParse(json['amount']?.toString() ?? '0') ?? 0.0,
      period: BudgetPeriod.fromString(json['period'] ?? 'MONTHLY'),
      createdAt: _parseDate(json['createdAt']),
      updatedAt: _parseDate(json['updatedAt']),
    );
  }

  static DateTime _parseDate(dynamic value) {
    if (value == null) return DateTime.now();
    if (value is DateTime) return value;
    final str = value.toString();
    if (str.length == 10 && str.contains('-')) {
      return DateTime.parse('${str}T00:00:00');
    }
    return DateTime.parse(str);
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category': category,
      'amount': amount,
      'period': period.value,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [id, category, amount, period];
}

class CreateBudgetDto {
  final String category;
  final double amount;
  final BudgetPeriod period;

  CreateBudgetDto({
    required this.category,
    required this.amount,
    this.period = BudgetPeriod.monthly,
  });

  Map<String, dynamic> toJson() {
    return {
      'category': category,
      'amount': amount,
      'period': period.value,
    };
  }
}

class UpdateBudgetDto {
  final String? category;
  final double? amount;
  final BudgetPeriod? period;

  UpdateBudgetDto({
    this.category,
    this.amount,
    this.period,
  });

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (category != null) json['category'] = category;
    if (amount != null) json['amount'] = amount;
    if (period != null) json['period'] = period!.value;
    return json;
  }
}
