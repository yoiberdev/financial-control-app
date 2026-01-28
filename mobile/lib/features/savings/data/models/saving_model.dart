import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

class SavingGoal extends Equatable {
  final String id;
  final String title;
  final double targetAmount;
  final double currentAmount;
  final DateTime? deadline;
  final Color color;
  final DateTime createdAt;
  final DateTime updatedAt;

  const SavingGoal({
    required this.id,
    required this.title,
    required this.targetAmount,
    this.currentAmount = 0,
    this.deadline,
    this.color = Colors.blue,
    required this.createdAt,
    required this.updatedAt,
  });

  double get progress => targetAmount > 0 ? (currentAmount / targetAmount) * 100 : 0;
  double get progressDecimal => targetAmount > 0 ? currentAmount / targetAmount : 0;
  bool get isCompleted => currentAmount >= targetAmount;

  factory SavingGoal.fromJson(Map<String, dynamic> json) {
    return SavingGoal(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      targetAmount: double.tryParse(json['targetAmount']?.toString() ?? '0') ?? 0.0,
      currentAmount: double.tryParse(json['currentAmount']?.toString() ?? '0') ?? 0.0,
      deadline: json['deadline'] != null ? _parseDate(json['deadline']) : null,
      color: json['color'] != null 
          ? Color(int.parse(json['color'].replaceFirst('#', '0xFF')))
          : Colors.blue,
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
      'targetAmount': targetAmount,
      'currentAmount': currentAmount,
      'deadline': deadline?.toIso8601String().split('T')[0],
      'color': '#${color.value.toRadixString(16).substring(2)}',
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  SavingGoal copyWith({
    String? id,
    String? title,
    double? targetAmount,
    double? currentAmount,
    DateTime? deadline,
    Color? color,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return SavingGoal(
      id: id ?? this.id,
      title: title ?? this.title,
      targetAmount: targetAmount ?? this.targetAmount,
      currentAmount: currentAmount ?? this.currentAmount,
      deadline: deadline ?? this.deadline,
      color: color ?? this.color,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [id, title, targetAmount, currentAmount, deadline, color];
}

class CreateSavingGoalDto {
  final String title;
  final double targetAmount;
  final double currentAmount;
  final DateTime? deadline;
  final Color? color;

  CreateSavingGoalDto({
    required this.title,
    required this.targetAmount,
    this.currentAmount = 0,
    this.deadline,
    this.color,
  });

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'targetAmount': targetAmount,
      'currentAmount': currentAmount,
      if (deadline != null) 'deadline': deadline!.toIso8601String().split('T')[0],
      if (color != null) 'color': '#${color!.value.toRadixString(16).substring(2)}',
    };
  }
}

class UpdateSavingGoalDto {
  final String? title;
  final double? targetAmount;
  final double? currentAmount;
  final DateTime? deadline;
  final Color? color;

  UpdateSavingGoalDto({
    this.title,
    this.targetAmount,
    this.currentAmount,
    this.deadline,
    this.color,
  });

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (title != null) json['title'] = title;
    if (targetAmount != null) json['targetAmount'] = targetAmount;
    if (currentAmount != null) json['currentAmount'] = currentAmount;
    if (deadline != null) json['deadline'] = deadline!.toIso8601String().split('T')[0];
    if (color != null) json['color'] = '#${color!.value.toRadixString(16).substring(2)}';
    return json;
  }
}
