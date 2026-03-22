import 'package:hive/hive.dart';

import 'habit_item.dart';
import 'roadmap_phase.dart';
import 'task_item.dart';

part 'user_profile.g.dart';

@HiveType(typeId: 1)
class UserProfile {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final List<HabitItem> nonNegotiables;

  @HiveField(3)
  final List<HabitItem> brainProtection;

  @HiveField(4)
  final List<String> moodLabels;

  @HiveField(5)
  final List<RoadmapPhase> roadmapPhases;

  @HiveField(6)
  final Map<String, dynamic> settings;

  @HiveField(7)
  final DateTime createdAt;

  @HiveField(8)
  final List<TaskItem> dailyTaskTemplates;

  const UserProfile({
    required this.id,
    required this.name,
    this.nonNegotiables = const [],
    this.brainProtection = const [],
    this.moodLabels = const [
      'Lost',
      'Depressed',
      'Low',
      'Good',
      'Energised',
      'Grateful',
    ],
    this.roadmapPhases = const [],
    this.settings = const {},
    this.dailyTaskTemplates = const [],
    required this.createdAt,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
    id: json['id'] as String,
    name: json['name'] as String,
    nonNegotiables: (json['nonNegotiables'] as List<dynamic>? ?? const [])
        .map((e) => HabitItem.fromJson(e as Map<String, dynamic>))
        .toList(),
    brainProtection: (json['brainProtection'] as List<dynamic>? ?? const [])
        .map((e) => HabitItem.fromJson(e as Map<String, dynamic>))
        .toList(),
    moodLabels: (json['moodLabels'] as List<dynamic>? ?? const [])
        .map((e) => e as String)
        .toList(),
    roadmapPhases: (json['roadmapPhases'] as List<dynamic>? ?? const [])
        .map((e) => RoadmapPhase.fromJson(e as Map<String, dynamic>))
        .toList(),
    settings: Map<String, dynamic>.from(
      json['settings'] as Map<String, dynamic>? ?? const {},
    ),
    dailyTaskTemplates: (json['dailyTaskTemplates'] as List<dynamic>? ?? const [])
        .map((e) => TaskItem.fromJson(e as Map<String, dynamic>))
        .toList(),
    createdAt: DateTime.parse(json['createdAt'] as String),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'nonNegotiables': nonNegotiables.map((h) => h.toJson()).toList(),
    'brainProtection': brainProtection.map((h) => h.toJson()).toList(),
    'moodLabels': moodLabels,
    'roadmapPhases': roadmapPhases.map((p) => p.toJson()).toList(),
    'settings': settings,
    'dailyTaskTemplates': dailyTaskTemplates.map((t) => t.toJson()).toList(),
    'createdAt': createdAt.toIso8601String(),
  };
}
