import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/budget_settings.dart';
import '../models/expense_entry.dart';
import '../services/hive_service.dart';

// Provider for today's expenses
final expenseProvider = StateNotifierProvider<ExpenseNotifier, List<ExpenseEntry>>((ref) {
  return ExpenseNotifier();
});

class ExpenseNotifier extends StateNotifier<List<ExpenseEntry>> {
  ExpenseNotifier() : super([]) {
    loadToday();
  }

  void loadToday() {
    final todayKey = _getTodayKey();
    final todayExpenses = HiveService.expenseBox.values
        .where((entry) => entry.dateKey == todayKey)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    state = todayExpenses;
  }

  Future<void> addExpense(double amount, String category, String note) async {
    final todayKey = _getTodayKey();
    final entry = ExpenseEntry(
      dateKey: todayKey,
      amount: amount,
      category: category,
      note: note,
    );

    await HiveService.saveExpenseEntry(entry);
    loadToday();
  }

  Future<void> deleteExpense(String id) async {
    await HiveService.deleteExpenseEntry(id);
    loadToday();
  }

  String _getTodayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }
}

// Provider for today's total spent
final todayTotalProvider = Provider<double>((ref) {
  final expenses = ref.watch(expenseProvider);
  return expenses.fold(0.0, (sum, expense) => sum + expense.amount);
});

// Provider for budget settings
final budgetProvider = StateNotifierProvider<BudgetNotifier, BudgetSettings>((ref) {
  return BudgetNotifier();
});

class BudgetNotifier extends StateNotifier<BudgetSettings> {
  BudgetNotifier() : super(HiveService.getBudgetSettings());

  Future<void> updateBudget(double amount) async {
    final newSettings = BudgetSettings(
      dailyBudget: amount,
      currency: state.currency,
      categories: state.categories,
    );
    await HiveService.saveBudgetSettings(newSettings);
    state = newSettings;
  }
}