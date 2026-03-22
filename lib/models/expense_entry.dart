import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

part 'expense_entry.g.dart';

@HiveType(typeId: 6)
class ExpenseEntry {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String dateKey;

  @HiveField(2)
  final double amount;

  @HiveField(3)
  final String category;

  @HiveField(4)
  final String note;

  @HiveField(5)
  final DateTime createdAt;

  ExpenseEntry({
    String? id,
    required this.dateKey,
    required this.amount,
    required this.category,
    this.note = '',
    DateTime? createdAt,
  }) :
    id = id ?? const Uuid().v4(),
    createdAt = createdAt ?? DateTime.now();

  factory ExpenseEntry.fromJson(Map<String, dynamic> json) => ExpenseEntry(
    id: json['id'] as String,
    dateKey: json['dateKey'] as String,
    amount: (json['amount'] as num).toDouble(),
    category: json['category'] as String,
    note: json['note'] as String? ?? '',
    createdAt: DateTime.parse(json['createdAt'] as String),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'dateKey': dateKey,
    'amount': amount,
    'category': category,
    'note': note,
    'createdAt': createdAt.toIso8601String(),
  };
}