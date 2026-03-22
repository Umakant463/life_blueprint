import 'package:hive/hive.dart';

part 'brain_dump_item.g.dart';

@HiveType(typeId: 3)
class BrainDumpItem {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String text;

  @HiveField(2)
  final List<String> imagePaths;

  @HiveField(3)
  final List<String> tags;

  @HiveField(4)
  final String monthKey;

  @HiveField(5)
  final String? aiSuggestion;

  @HiveField(6)
  final bool isActedOn;

  @HiveField(7)
  final DateTime createdAt;

  const BrainDumpItem({
    required this.id,
    required this.text,
    this.imagePaths = const [],
    this.tags = const [],
    required this.monthKey,
    this.aiSuggestion,
    this.isActedOn = false,
    required this.createdAt,
  });

  factory BrainDumpItem.fromJson(Map<String, dynamic> json) => BrainDumpItem(
    id: json['id'] as String,
    text: json['text'] as String,
    imagePaths: (json['imagePaths'] as List<dynamic>? ?? const [])
        .map((e) => e as String)
        .toList(),
    tags: (json['tags'] as List<dynamic>? ?? const [])
        .map((e) => e as String)
        .toList(),
    monthKey: json['monthKey'] as String,
    aiSuggestion: json['aiSuggestion'] as String?,
    isActedOn: json['isActedOn'] as bool? ?? false,
    createdAt: DateTime.parse(json['createdAt'] as String),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'text': text,
    'imagePaths': imagePaths,
    'tags': tags,
    'monthKey': monthKey,
    'aiSuggestion': aiSuggestion,
    'isActedOn': isActedOn,
    'createdAt': createdAt.toIso8601String(),
  };
}
