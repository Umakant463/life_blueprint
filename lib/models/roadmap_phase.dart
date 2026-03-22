import 'package:hive/hive.dart';

import 'milestone_item.dart';

part 'roadmap_phase.g.dart';

@HiveType(typeId: 4)
class RoadmapPhase {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String duration;

  @HiveField(3)
  final String goal;

  @HiveField(4)
  final List<String> actions;

  @HiveField(5)
  final List<MilestoneItem> milestones;

  @HiveField(6)
  final String colorKey;

  @HiveField(7)
  final int sortOrder;

  const RoadmapPhase({
    required this.id,
    required this.title,
    required this.duration,
    required this.goal,
    this.actions = const [],
    this.milestones = const [],
    required this.colorKey,
    required this.sortOrder,
  });

  RoadmapPhase copyWith({
    String? id,
    String? title,
    String? duration,
    String? goal,
    List<String>? actions,
    List<MilestoneItem>? milestones,
    String? colorKey,
    int? sortOrder,
  }) {
    return RoadmapPhase(
      id: id ?? this.id,
      title: title ?? this.title,
      duration: duration ?? this.duration,
      goal: goal ?? this.goal,
      actions: actions ?? this.actions,
      milestones: milestones ?? this.milestones,
      colorKey: colorKey ?? this.colorKey,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  factory RoadmapPhase.fromJson(Map<String, dynamic> json) => RoadmapPhase(
    id: json['id'] as String,
    title: json['title'] as String,
    duration: json['duration'] as String,
    goal: json['goal'] as String,
    actions: (json['actions'] as List<dynamic>? ?? const [])
        .map((e) => e as String)
        .toList(),
    milestones: (json['milestones'] as List<dynamic>? ?? const [])
        .map((e) => MilestoneItem.fromJson(e as Map<String, dynamic>))
        .toList(),
    colorKey: json['colorKey'] as String,
    sortOrder: json['sortOrder'] as int,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'duration': duration,
    'goal': goal,
    'actions': actions,
    'milestones': milestones.map((m) => m.toJson()).toList(),
    'colorKey': colorKey,
    'sortOrder': sortOrder,
  };
}
