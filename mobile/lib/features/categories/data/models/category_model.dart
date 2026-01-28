import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

class Category extends Equatable {
  final String id;
  final String name;
  final Color color;
  final bool isDefault;

  const Category({
    required this.id,
    required this.name,
    required this.color,
    this.isDefault = false,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      color: json['color'] != null 
          ? Color(int.parse(json['color'].replaceFirst('#', '0xFF')))
          : Colors.grey,
      isDefault: json['isDefault'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'color': '#${color.value.toRadixString(16).substring(2)}',
      'isDefault': isDefault,
    };
  }

  @override
  List<Object?> get props => [id, name, color, isDefault];
}

class CreateCategoryDto {
  final String name;
  final Color color;

  CreateCategoryDto({
    required this.name,
    required this.color,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'color': '#${color.value.toRadixString(16).substring(2)}',
    };
  }
}

class UpdateCategoryDto {
  final String? name;
  final Color? color;

  UpdateCategoryDto({
    this.name,
    this.color,
  });

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (name != null) json['name'] = name;
    if (color != null) json['color'] = '#${color!.value.toRadixString(16).substring(2)}';
    return json;
  }
}
