import 'package:hive/hive.dart';

part 'milestone_item.g.dart';

@HiveType(typeId: 5)
class MilestoneItem {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String label;

  @HiveField(2)
  final bool isCompleted;

  @HiveField(3)
  final DateTime? completedAt;

  const MilestoneItem({
    required this.id,
    required this.label,
    this.isCompleted = false,
    this.completedAt,
  });

  MilestoneItem copyWith({
    String? id,
    String? label,
    bool? isCompleted,
    DateTime? completedAt,
  }) {
    return MilestoneItem(
      id: id ?? this.id,
      label: label ?? this.label,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  factory MilestoneItem.fromJson(Map<String, dynamic> json) => MilestoneItem(
    id: json['id'] as String,
    label: json['label'] as String,
    isCompleted: json['isCompleted'] as bool? ?? false,
    completedAt: json['completedAt'] == null
        ? null
        : DateTime.parse(json['completedAt'] as String),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'label': label,
    'isCompleted': isCompleted,
    'completedAt': completedAt?.toIso8601String(),
  };
}
