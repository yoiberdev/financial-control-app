import 'package:equatable/equatable.dart';
import 'package:financial_control/core/constants/enums.dart';

class Expense extends Equatable {
  final String id;
  final String title;
  final double amount;
  final String category;
  final DateTime date;
  final bool isRecurring;
  final Frequency? frequency;
  final DateTime? nextOccurrence;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Expense({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    this.isRecurring = false,
    this.frequency,
    this.nextOccurrence,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      amount: double.tryParse(json['amount']?.toString() ?? '0') ?? 0.0,
      category: json['category'] ?? '',
      date: _parseDate(json['date']),
      isRecurring: json['isRecurring'] ?? false,
      frequency: json['frequency'] != null 
          ? Frequency.fromString(json['frequency']) 
          : null,
      nextOccurrence: json['nextOccurrence'] != null 
          ? _parseDate(json['nextOccurrence']) 
          : null,
      createdAt: _parseDate(json['createdAt']),
      updatedAt: _parseDate(json['updatedAt']),
    );
  }

  static DateTime _parseDate(dynamic value) {
    if (value == null) return DateTime.now();
    if (value is DateTime) return value;
    final str = value.toString();
    // Handle date-only format "2025-12-01"
    if (str.length == 10 && str.contains('-')) {
      return DateTime.parse('${str}T00:00:00');
    }
    return DateTime.parse(str);
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'category': category,
      'date': date.toIso8601String().split('T')[0],
      'isRecurring': isRecurring,
      'frequency': frequency?.value,
      'nextOccurrence': nextOccurrence?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [id, title, amount, category, date, isRecurring, frequency];
}

class CreateExpenseDto {
  final String title;
  final double amount;
  final String category;
  final DateTime date;
  final bool isRecurring;
  final Frequency? frequency;

  CreateExpenseDto({
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    this.isRecurring = false,
    this.frequency,
  });

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'amount': amount,
      'category': category,
      'date': date.toIso8601String().split('T')[0],
      'isRecurring': isRecurring,
      if (isRecurring && frequency != null) 'frequency': frequency!.value,
    };
  }
}

class UpdateExpenseDto {
  final String? title;
  final double? amount;
  final String? category;
  final DateTime? date;
  final bool? isRecurring;
  final Frequency? frequency;

  UpdateExpenseDto({
    this.title,
    this.amount,
    this.category,
    this.date,
    this.isRecurring,
    this.frequency,
  });

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (title != null) json['title'] = title;
    if (amount != null) json['amount'] = amount;
    if (category != null) json['category'] = category;
    if (date != null) json['date'] = date!.toIso8601String().split('T')[0];
    if (isRecurring != null) json['isRecurring'] = isRecurring;
    if (frequency != null) json['frequency'] = frequency!.value;
    return json;
  }
}
