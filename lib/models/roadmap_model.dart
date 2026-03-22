import 'package:hive/hive.dart';

import 'roadmap_phase.dart';

part 'roadmap_model.g.dart';

@HiveType(typeId: 9)
class RoadmapModel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String? description;

  @HiveField(3)
  final List<RoadmapPhase> phases;

  @HiveField(4)
  final DateTime createdAt;

  @HiveField(5)
  final bool isActive;

  const RoadmapModel({
    required this.id,
    required this.title,
    this.description,
    this.phases = const [],
    required this.createdAt,
    this.isActive = false,
  });

  RoadmapModel copyWith({
    String? id,
    String? title,
    String? description,
    List<RoadmapPhase>? phases,
    DateTime? createdAt,
    bool? isActive,
  }) {
    return RoadmapModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      phases: phases ?? this.phases,
      createdAt: createdAt ?? this.createdAt,
      isActive: isActive ?? this.isActive,
    );
  }

  factory RoadmapModel.fromJson(Map<String, dynamic> json) => RoadmapModel(
        id: json['id'] as String,
        title: json['title'] as String,
        description: json['description'] as String?,
        phases: (json['phases'] as List<dynamic>?)
                ?.map((e) => RoadmapPhase.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
        createdAt: DateTime.parse(json['createdAt'] as String),
        isActive: json['isActive'] as bool? ?? false,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'phases': phases.map((phase) => phase.toJson()).toList(),
        'createdAt': createdAt.toIso8601String(),
        'isActive': isActive,
      };
}
