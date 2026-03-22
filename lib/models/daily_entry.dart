import 'package:hive/hive.dart';

part 'daily_entry.g.dart';

@HiveType(typeId: 2)
class DailyEntry {
  @HiveField(0)
  final String dateKey;

  @HiveField(1)
  final Map<String, bool> checks;

  @HiveField(2)
  final String mood;

  @HiveField(3)
  final String note;

  @HiveField(4)
  final Map<String, dynamic> metadata;

  @HiveField(5)
  final DateTime savedAt;

  const DailyEntry({
    required this.dateKey,
    this.checks = const {},
    this.mood = '',
    this.note = '',
    this.metadata = const {},
    required this.savedAt,
  });

  factory DailyEntry.fromJson(Map<String, dynamic> json) => DailyEntry(
    dateKey: json['dateKey'] as String,
    checks: (json['checks'] as Map<String, dynamic>? ?? const {}).map(
      (k, v) => MapEntry(k, v as bool),
    ),
    mood: json['mood'] as String? ?? '',
    note: json['note'] as String? ?? '',
    metadata: Map<String, dynamic>.from(
      json['metadata'] as Map<String, dynamic>? ?? const {},
    ),
    savedAt: DateTime.parse(json['savedAt'] as String),
  );

  Map<String, dynamic> toJson() => {
    'dateKey': dateKey,
    'checks': checks,
    'mood': mood,
    'note': note,
    'metadata': metadata,
    'savedAt': savedAt.toIso8601String(),
  };
}
