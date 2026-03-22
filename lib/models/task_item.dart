import 'package:hive/hive.dart';

part 'task_item.g.dart';

@HiveType(typeId: 8)
class TaskItem {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String label;

  @HiveField(2)
  final String? emoji;

  @HiveField(3)
  final bool isCompleted;

  @HiveField(4)
  final String dateKey;

  @HiveField(5)
  final int sortOrder;

  @HiveField(6)
  final DateTime createdAt;

  const TaskItem({
    required this.id,
    required this.label,
    this.emoji,
    this.isCompleted = false,
    required this.dateKey,
    required this.sortOrder,
    required this.createdAt,
  });

  TaskItem copyWith({
    String? id,
    String? label,
    String? emoji,
    bool? isCompleted,
    String? dateKey,
    int? sortOrder,
    DateTime? createdAt,
  }) {
    return TaskItem(
      id: id ?? this.id,
      label: label ?? this.label,
      emoji: emoji ?? this.emoji,
      isCompleted: isCompleted ?? this.isCompleted,
      dateKey: dateKey ?? this.dateKey,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  factory TaskItem.fromJson(Map<String, dynamic> json) => TaskItem(
        id: json['id'] as String,
        label: json['label'] as String,
        emoji: json['emoji'] as String?,
        isCompleted: json['isCompleted'] as bool? ?? false,
        dateKey: json['dateKey'] as String,
        sortOrder: json['sortOrder'] as int,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'emoji': emoji,
        'isCompleted': isCompleted,
        'dateKey': dateKey,
        'sortOrder': sortOrder,
        'createdAt': createdAt.toIso8601String(),
      };
}
