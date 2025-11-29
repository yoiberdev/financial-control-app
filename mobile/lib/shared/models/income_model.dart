import 'transaction.dart';

class Income implements Transaction {
  @override
  final String id;
  @override
  final String title;
  @override
  final double amount;
  @override
  final DateTime date;
  final bool isRecurring;
  final String? frequency;
  final String source;
  final String? nextOccurrence;

  Income({
    required this.id,
    required this.title,
    required this.amount,
    required this.date,
    this.isRecurring = false,
    this.frequency,
    this.source = '',
    this.nextOccurrence,
  });

  factory Income.fromJson(Map<String, dynamic> json) {
    return Income(
      id: json['id'],
      title: json['title'],
      amount: double.parse(json['amount'].toString()),
      date: DateTime.parse(json['date']),
      isRecurring: json['isRecurring'] ?? false,
      frequency: json['frequency'],
      source: json['source'] ?? '',
      nextOccurrence: json['nextOccurrence'],
    );
  }
}
