import 'package:hive/hive.dart';

part 'budget_settings.g.dart';

@HiveType(typeId: 7)
class BudgetSettings {
  @HiveField(0)
  final double dailyBudget;

  @HiveField(1)
  final String currency;

  @HiveField(2)
  final List<String> categories;

  const BudgetSettings({
    this.dailyBudget = 1000.0,
    this.currency = "₹",
    this.categories = const [
      "Food",
      "Travel",
      "Shopping",
      "Bills",
      "Entertainment",
      "Other"
    ],
  });

  factory BudgetSettings.fromJson(Map<String, dynamic> json) => BudgetSettings(
    dailyBudget: (json['dailyBudget'] as num?)?.toDouble() ?? 1000.0,
    currency: json['currency'] as String? ?? "₹",
    categories: (json['categories'] as List<dynamic>?)?.map((e) => e as String).toList() ?? const [
      "Food",
      "Travel",
      "Shopping",
      "Bills",
      "Entertainment",
      "Other"
    ],
  );

  Map<String, dynamic> toJson() => {
    'dailyBudget': dailyBudget,
    'currency': currency,
    'categories': categories,
  };
}