import '../../domain/entities/goal.dart';

/// Modelo para almacenamiento local de metas
/// Se usa con Hive como Map<String, dynamic>
class GoalHiveModel {
  final String id;
  final String name;
  final String? description;
  final double targetAmount;
  final double currentAmount;
  final DateTime? deadline;
  final String colorHex;
  final String iconName;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isSynced;
  final bool isCompleted;
  final bool isDeleted;
  final List<GoalDepositHiveModel> deposits;

  const GoalHiveModel({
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
    this.isSynced = false,
    this.isCompleted = false,
    this.isDeleted = false,
    this.deposits = const [],
  });

  /// Convierte a Map para almacenar en Hive
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'targetAmount': targetAmount,
      'currentAmount': currentAmount,
      'deadline': deadline?.toIso8601String(),
      'colorHex': colorHex,
      'iconName': iconName,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'isSynced': isSynced,
      'isCompleted': isCompleted,
      'isDeleted': isDeleted,
      'deposits': deposits.map((d) => d.toMap()).toList(),
    };
  }

  /// Crea desde Map almacenado en Hive
  factory GoalHiveModel.fromMap(Map<String, dynamic> map) {
    return GoalHiveModel(
      id: map['id'] as String,
      name: map['name'] as String,
      description: map['description'] as String?,
      targetAmount: (map['targetAmount'] as num).toDouble(),
      currentAmount: (map['currentAmount'] as num).toDouble(),
      deadline: map['deadline'] != null ? DateTime.parse(map['deadline'] as String) : null,
      colorHex: map['colorHex'] as String,
      iconName: map['iconName'] as String,
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: DateTime.parse(map['updatedAt'] as String),
      isSynced: map['isSynced'] as bool? ?? false,
      isCompleted: map['isCompleted'] as bool? ?? false,
      isDeleted: map['isDeleted'] as bool? ?? false,
      deposits: (map['deposits'] as List<dynamic>?)
              ?.map((d) => GoalDepositHiveModel.fromMap(d as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  /// Convierte a entidad de dominio
  Goal toEntity() {
    return Goal(
      id: id,
      name: name,
      description: description,
      targetAmount: targetAmount,
      currentAmount: currentAmount,
      deadline: deadline,
      colorHex: colorHex,
      iconName: iconName,
      createdAt: createdAt,
      updatedAt: updatedAt,
      isSynced: isSynced,
      isCompleted: isCompleted,
      isDeleted: isDeleted,
      deposits: deposits.map((d) => d.toEntity()).toList(),
    );
  }

  /// Crea desde entidad de dominio
  factory GoalHiveModel.fromEntity(Goal entity) {
    return GoalHiveModel(
      id: entity.id,
      name: entity.name,
      description: entity.description,
      targetAmount: entity.targetAmount,
      currentAmount: entity.currentAmount,
      deadline: entity.deadline,
      colorHex: entity.colorHex,
      iconName: entity.iconName,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
      isSynced: entity.isSynced,
      isCompleted: entity.isCompleted,
      isDeleted: entity.isDeleted,
      deposits: entity.deposits.map((d) => GoalDepositHiveModel.fromEntity(d)).toList(),
    );
  }

  /// Crea una copia con cambios
  GoalHiveModel copyWith({
    String? id,
    String? name,
    String? description,
    double? targetAmount,
    double? currentAmount,
    DateTime? deadline,
    String? colorHex,
    String? iconName,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isSynced,
    bool? isCompleted,
    bool? isDeleted,
    List<GoalDepositHiveModel>? deposits,
  }) {
    return GoalHiveModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      targetAmount: targetAmount ?? this.targetAmount,
      currentAmount: currentAmount ?? this.currentAmount,
      deadline: deadline ?? this.deadline,
      colorHex: colorHex ?? this.colorHex,
      iconName: iconName ?? this.iconName,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isSynced: isSynced ?? this.isSynced,
      isCompleted: isCompleted ?? this.isCompleted,
      isDeleted: isDeleted ?? this.isDeleted,
      deposits: deposits ?? this.deposits,
    );
  }
}

/// Modelo para depósitos/retiros
class GoalDepositHiveModel {
  final String id;
  final String goalId;
  final double amount;
  final String type;
  final String? note;
  final DateTime date;

  const GoalDepositHiveModel({
    required this.id,
    required this.goalId,
    required this.amount,
    required this.type,
    this.note,
    required this.date,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'goalId': goalId,
      'amount': amount,
      'type': type,
      'note': note,
      'date': date.toIso8601String(),
    };
  }

  factory GoalDepositHiveModel.fromMap(Map<String, dynamic> map) {
    return GoalDepositHiveModel(
      id: map['id'] as String,
      goalId: map['goalId'] as String,
      amount: (map['amount'] as num).toDouble(),
      type: map['type'] as String,
      note: map['note'] as String?,
      date: DateTime.parse(map['date'] as String),
    );
  }

  GoalDeposit toEntity() {
    return GoalDeposit(
      id: id,
      goalId: goalId,
      amount: amount,
      type: type == 'deposit' ? GoalDepositType.deposit : GoalDepositType.withdrawal,
      note: note,
      date: date,
    );
  }

  factory GoalDepositHiveModel.fromEntity(GoalDeposit entity) {
    return GoalDepositHiveModel(
      id: entity.id,
      goalId: entity.goalId,
      amount: entity.amount,
      type: entity.type.name,
      note: entity.note,
      date: entity.date,
    );
  }
}
