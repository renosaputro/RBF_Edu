import 'package:flutter/material.dart';

class SubjectModel {
  final String id;
  final String name;
  final String jenjang;
  final int kelas;
  final String description;
  final String iconKey;
  final int colorHex;
  final int totalLessons;
  final int completedLessons;
  final bool isDownloaded;

  const SubjectModel({
    required this.id,
    required this.name,
    required this.jenjang,
    required this.kelas,
    required this.description,
    required this.iconKey,
    required this.colorHex,
    this.totalLessons = 0,
    this.completedLessons = 0,
    this.isDownloaded = false,
  });

  double get progress =>
      totalLessons == 0 ? 0.0 : (completedLessons / totalLessons).clamp(0.0, 1.0);

  Color get color => Color(colorHex);

  SubjectModel copyWith({
    int? totalLessons,
    int? completedLessons,
    bool? isDownloaded,
  }) {
    return SubjectModel(
      id: id,
      name: name,
      jenjang: jenjang,
      kelas: kelas,
      description: description,
      iconKey: iconKey,
      colorHex: colorHex,
      totalLessons: totalLessons ?? this.totalLessons,
      completedLessons: completedLessons ?? this.completedLessons,
      isDownloaded: isDownloaded ?? this.isDownloaded,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'jenjang': jenjang,
      'kelas': kelas,
      'description': description,
      'icon_key': iconKey,
      'color_hex': colorHex,
      'is_downloaded': isDownloaded ? 1 : 0,
    };
  }

  factory SubjectModel.fromMap(Map<String, dynamic> map) {
    return SubjectModel(
      id: map['id'] as String,
      name: map['name'] as String,
      jenjang: map['jenjang'] as String,
      kelas: (map['kelas'] as num?)?.toInt() ?? 7,
      description: map['description'] as String,
      iconKey: map['icon_key'] as String,
      colorHex: (map['color_hex'] as num).toInt(),
      totalLessons: (map['total_lessons'] as num?)?.toInt() ?? 0,
      completedLessons: (map['completed_lessons'] as num?)?.toInt() ?? 0,
      isDownloaded: (map['is_downloaded'] as num?)?.toInt() == 1,
    );
  }
}
