import 'package:flutter/material.dart';

class SavedPlaceModel {
  final int? id;
  final String name;
  final int icon; // IconData.codePoint
  final double? lat;
  final double? lng;
  final String? updatedAt; // ISO8601, null if never set

  const SavedPlaceModel({
    this.id,
    required this.name,
    required this.icon,
    this.lat,
    this.lng,
    this.updatedAt,
  });

  IconData get iconData => IconData(icon, fontFamily: 'MaterialIcons');
  bool get hasLocation => lat != null && lng != null;

  SavedPlaceModel copyWith({
    int? id,
    String? name,
    int? icon,
    double? lat,
    double? lng,
    String? updatedAt,
  }) {
    return SavedPlaceModel(
      id: id ?? this.id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'icon': icon,
      'lat': lat,
      'lng': lng,
      'updatedAt': updatedAt,
    };
  }

  factory SavedPlaceModel.fromMap(Map<String, dynamic> map) {
    return SavedPlaceModel(
      id: map['id'] as int?,
      name: map['name'] as String,
      icon: map['icon'] as int,
      lat: map['lat'] as double?,
      lng: map['lng'] as double?,
      updatedAt: map['updatedAt'] as String?,
    );
  }
}
