import '../../domain/entities/goal.dart';

/// DTO para metas desde/hacia la API
class GoalDto {
  final String id;
  final String name;
  final String? description;
  final double targetAmount;
  final double currentAmount;
  final String? deadline;
  final String colorHex;
  final String iconName;
  final String createdAt;
  final String updatedAt;
  final bool isCompleted;
  final bool isDeleted;
  final List<GoalDepositDto> deposits;

  const GoalDto({
    required this.id,
    required this.name,
    this.description,
    required this.targetAmount,
    required this.currentAmount,
    this.deadline,
    required this.colorHex,
    required this.iconName,
    required this.createdAt,
    required this.updatedAt,
    required this.isCompleted,
    required this.isDeleted,
    required this.deposits,
  });

  /// Crea un DTO desde JSON de la API
  factory GoalDto.fromJson(Map<String, dynamic> json) {
    return GoalDto(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      targetAmount: (json['targetAmount'] as num? ?? json['target_amount'] as num).toDouble(),
      currentAmount: (json['currentAmount'] as num? ?? json['current_amount'] as num? ?? 0).toDouble(),
      deadline: json['deadline'] as String?,
      colorHex: json['colorHex'] as String? ?? json['color_hex'] as String? ?? '#2563EB',
      iconName: json['iconName'] as String? ?? json['icon_name'] as String? ?? 'savings',
      createdAt: json['createdAt'] as String? ?? json['created_at'] as String,
      updatedAt: json['updatedAt'] as String? ?? json['updated_at'] as String,
      isCompleted: json['isCompleted'] as bool? ?? json['is_completed'] as bool? ?? false,
      isDeleted: json['isDeleted'] as bool? ?? json['is_deleted'] as bool? ?? false,
      deposits: (json['deposits'] as List<dynamic>?)
              ?.map((e) => GoalDepositDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  /// Convierte a JSON para enviar a la API
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      if (description != null) 'description': description,
      'targetAmount': targetAmount,
      'currentAmount': currentAmount,
      if (deadline != null) 'deadline': deadline,
      'colorHex': colorHex,
      'iconName': iconName,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'isCompleted': isCompleted,
      'isDeleted': isDeleted,
      'deposits': deposits.map((d) => d.toJson()).toList(),
    };
  }

  /// Convierte a entidad de dominio
  Goal toEntity() {
    return Goal(
      id: id,
      name: name,
      description: description,
      targetAmount: targetAmount,
      currentAmount: currentAmount,
      deadline: deadline != null ? DateTime.parse(deadline!) : null,
      colorHex: colorHex,
      iconName: iconName,
      createdAt: DateTime.parse(createdAt),
      updatedAt: DateTime.parse(updatedAt),
      isSynced: true,
      isCompleted: isCompleted,
      isDeleted: isDeleted,
      deposits: deposits.map((d) => d.toEntity()).toList(),
    );
  }

  /// Crea un DTO desde una entidad de dominio
  factory GoalDto.fromEntity(Goal entity) {
    return GoalDto(
      id: entity.id,
      name: entity.name,
      description: entity.description,
      targetAmount: entity.targetAmount,
      currentAmount: entity.currentAmount,
      deadline: entity.deadline?.toIso8601String(),
      colorHex: entity.colorHex,
      iconName: entity.iconName,
      createdAt: entity.createdAt.toIso8601String(),
      updatedAt: entity.updatedAt.toIso8601String(),
      isCompleted: entity.isCompleted,
      isDeleted: entity.isDeleted,
      deposits: entity.deposits.map((d) => GoalDepositDto.fromEntity(d)).toList(),
    );
  }
}

/// DTO para depósitos/retiros de meta
class GoalDepositDto {
  final String id;
  final String goalId;
  final double amount;
  final String type;
  final String? note;
  final String date;

  const GoalDepositDto({
    required this.id,
    required this.goalId,
    required this.amount,
    required this.type,
    this.note,
    required this.date,
  });

  factory GoalDepositDto.fromJson(Map<String, dynamic> json) {
    return GoalDepositDto(
      id: json['id'] as String,
      goalId: json['goalId'] as String? ?? json['goal_id'] as String,
      amount: (json['amount'] as num).toDouble(),
      type: json['type'] as String,
      note: json['note'] as String?,
      date: json['date'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'goalId': goalId,
      'amount': amount,
      'type': type,
      if (note != null) 'note': note,
      'date': date,
    };
  }

  GoalDeposit toEntity() {
    return GoalDeposit(
      id: id,
      goalId: goalId,
      amount: amount,
      type: type == 'deposit' ? GoalDepositType.deposit : GoalDepositType.withdrawal,
      note: note,
      date: DateTime.parse(date),
    );
  }

  factory GoalDepositDto.fromEntity(GoalDeposit entity) {
    return GoalDepositDto(
      id: entity.id,
      goalId: entity.goalId,
      amount: entity.amount,
      type: entity.type.name,
      note: entity.note,
      date: entity.date.toIso8601String(),
    );
  }
}
