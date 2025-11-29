import 'transaction.dart';

class Expense implements Transaction {
  @override
  final String id;
  @override
  final String title;
  @override
  final double amount;
  final String category;
  @override
  final DateTime date;
  final bool isRecurring;
  final String? frequency;
  final String? nextOccurrence;

  Expense({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    this.isRecurring = false,
    this.frequency,
    this.nextOccurrence,
  });

  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      id: json['id'],
      title: json['title'],
      amount: double.parse(json['amount'].toString()),
      category: json['category'],
      date: DateTime.parse(json['date']),
      isRecurring: json['isRecurring'] ?? false,
      frequency: json['frequency'],
      nextOccurrence: json['nextOccurrence'],
    );
  }
}
