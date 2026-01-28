import 'package:equatable/equatable.dart';
import 'package:financial_control/core/constants/enums.dart';

class Income extends Equatable {
  final String id;
  final String title;
  final double amount;
  final String source;
  final DateTime date;
  final bool isRecurring;
  final Frequency? frequency;
  final DateTime? nextOccurrence;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Income({
    required this.id,
    required this.title,
    required this.amount,
    required this.source,
    required this.date,
    this.isRecurring = false,
    this.frequency,
    this.nextOccurrence,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Income.fromJson(Map<String, dynamic> json) {
    return Income(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      amount: double.tryParse(json['amount']?.toString() ?? '0') ?? 0.0,
      source: json['source'] ?? 'Otros',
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
      'source': source,
      'date': date.toIso8601String().split('T')[0],
      'isRecurring': isRecurring,
      'frequency': frequency?.value,
      'nextOccurrence': nextOccurrence?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [id, title, amount, source, date, isRecurring, frequency];
}

class CreateIncomeDto {
  final String title;
  final double amount;
  final String source;
  final DateTime date;
  final bool isRecurring;
  final Frequency? frequency;

  CreateIncomeDto({
    required this.title,
    required this.amount,
    required this.source,
    required this.date,
    this.isRecurring = false,
    this.frequency,
  });

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'amount': amount,
      'source': source,
      'date': date.toIso8601String().split('T')[0],
      'isRecurring': isRecurring,
      if (isRecurring && frequency != null) 'frequency': frequency!.value,
    };
  }
}

class UpdateIncomeDto {
  final String? title;
  final double? amount;
  final String? source;
  final DateTime? date;
  final bool? isRecurring;
  final Frequency? frequency;

  UpdateIncomeDto({
    this.title,
    this.amount,
    this.source,
    this.date,
    this.isRecurring,
    this.frequency,
  });

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (title != null) json['title'] = title;
    if (amount != null) json['amount'] = amount;
    if (source != null) json['source'] = source;
    if (date != null) json['date'] = date!.toIso8601String().split('T')[0];
    if (isRecurring != null) json['isRecurring'] = isRecurring;
    if (frequency != null) json['frequency'] = frequency!.value;
    return json;
  }
}
