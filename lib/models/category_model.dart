import 'package:flutter/material.dart';

class CategoryModel {
  final int? id;
  final String name;
  final int icon; // IconData.codePoint
  final int color; // Color.value

  const CategoryModel({
    this.id,
    required this.name,
    required this.icon,
    required this.color,
  });

  IconData get iconData => IconData(icon, fontFamily: 'MaterialIcons');
  Color get colorValue => Color(color);

  CategoryModel copyWith({
    int? id,
    String? name,
    int? icon,
    int? color,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      color: color ?? this.color,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'icon': icon,
      'color': color,
    };
  }

  factory CategoryModel.fromMap(Map<String, dynamic> map) {
    return CategoryModel(
      id: map['id'] as int?,
      name: map['name'] as String,
      icon: map['icon'] as int,
      color: map['color'] as int,
    );
  }
}
