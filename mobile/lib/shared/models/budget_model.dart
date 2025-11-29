class Budget {
  final String id;
  final String category;
  final double amount;
  final String period; // 'MONTHLY' | 'YEARLY'
  final DateTime createdAt;

  Budget({
    required this.id,
    required this.category,
    required this.amount,
    required this.period,
    required this.createdAt,
  });

  factory Budget.fromJson(Map<String, dynamic> json) {
    return Budget(
      id: json['id'],
      category: json['category'],
      amount: double.parse(json['amount'].toString()),
      period: json['period'] ?? 'MONTHLY',
      createdAt: DateTime.parse(json['createdAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category': category,
      'amount': amount,
      'period': period,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
