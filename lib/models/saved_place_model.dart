import 'package:flutter/material.dart';

class SavedPlaceModel {
  final int? id;
  final String name;
  final int icon; // IconData.codePoint
  final double? lat;
  final double? lng;
  final String? updatedAt; // ISO8601, null if never set
  final String? sourceUrl; // original share link, used as a fallback for Show Map

  const SavedPlaceModel({
    this.id,
    required this.name,
    required this.icon,
    this.lat,
    this.lng,
    this.updatedAt,
    this.sourceUrl,
  });

  IconData get iconData => IconData(icon, fontFamily: 'MaterialIcons');
  bool get hasLocation => lat != null && lng != null;
  bool get canShowMap => hasLocation || sourceUrl != null;

  SavedPlaceModel copyWith({
    int? id,
    String? name,
    int? icon,
    double? lat,
    double? lng,
    String? updatedAt,
    String? sourceUrl,
  }) {
    return SavedPlaceModel(
      id: id ?? this.id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      updatedAt: updatedAt ?? this.updatedAt,
      sourceUrl: sourceUrl ?? this.sourceUrl,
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
      'sourceUrl': sourceUrl,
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
      sourceUrl: map['sourceUrl'] as String?,
    );
  }
}
