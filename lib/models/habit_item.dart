import 'package:hive/hive.dart';

part 'habit_item.g.dart';

@HiveType(typeId: 0)
class HabitItem {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String label;

  @HiveField(2)
  final String? emoji;

  @HiveField(3)
  final String category;

  @HiveField(4)
  final bool isActive;

  @HiveField(5)
  final int sortOrder;

  const HabitItem({
    required this.id,
    required this.label,
    this.emoji,
    required this.category,
    this.isActive = true,
    required this.sortOrder,
  });

  factory HabitItem.fromJson(Map<String, dynamic> json) => HabitItem(
    id: json['id'] as String,
    label: json['label'] as String,
    emoji: json['emoji'] as String?,
    category: json['category'] as String,
    isActive: json['isActive'] as bool? ?? true,
    sortOrder: json['sortOrder'] as int,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'label': label,
    'emoji': emoji,
    'category': category,
    'isActive': isActive,
    'sortOrder': sortOrder,
  };
}
