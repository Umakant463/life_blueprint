import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

import '../models/daily_entry.dart';
import '../models/user_profile.dart';
import '../providers/task_provider.dart';
import '../services/hive_service.dart';
import '../services/streak_service.dart';

final profileProvider = Provider<UserProfile?>((ref) {
  return HiveService.getProfile();
});

class DailyEntryNotifier extends StateNotifier<DailyEntry> {
  DailyEntryNotifier() : super(_loadTodaysEntry());

  static DailyEntry _loadTodaysEntry() {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final entry = HiveService.getDailyEntry(today);

    if (entry != null) {
      return entry;
    }

    return DailyEntry(
      dateKey: today,
      checks: {},
      mood: '',
      note: '',
      savedAt: DateTime.now(),
    );
  }

  void toggleCheck(String habitId) {
    final current = state.checks[habitId] ?? false;
    state = state.copyWith(
      checks: {...state.checks, habitId: !current},
    );
  }

  void setMood(String mood) {
    state = state.copyWith(mood: mood);
  }

  void setNote(String note) {
    state = state.copyWith(note: note);
  }

  Future<int> saveEntry() async {
    final updatedEntry = state.copyWith(savedAt: DateTime.now());
    try {
      await HiveService.saveDailyEntry(updatedEntry);
    } catch (e) {
      debugPrint('Save failed: $e');
      rethrow;
    }

    // Calculate and return streak
    final profile = HiveService.getProfile();
    if (profile == null) return 0;

    final nonNegIds = profile.nonNegotiables.map((h) => h.id).toList();
    final streak = await StreakService.calculateStreak(nonNegIds);

    return streak;
  }
}

extension DailyEntryCopyWith on DailyEntry {
  DailyEntry copyWith({
    String? dateKey,
    Map<String, bool>? checks,
    String? mood,
    String? note,
    Map<String, dynamic>? metadata,
    DateTime? savedAt,
  }) {
    return DailyEntry(
      dateKey: dateKey ?? this.dateKey,
      checks: checks ?? this.checks,
      mood: mood ?? this.mood,
      note: note ?? this.note,
      metadata: metadata ?? this.metadata,
      savedAt: savedAt ?? this.savedAt,
    );
  }
}

final dailyProvider = StateNotifierProvider<DailyEntryNotifier, DailyEntry>(
  (ref) => DailyEntryNotifier(),
);

final todayScoreProvider = Provider<int>((ref) {
  final entry = ref.watch(dailyProvider);
  final profile = HiveService.getProfile();
  final tasks = ref.watch(taskListProvider);

  if (profile == null) return 0;

  final allHabits = [
    ...profile.nonNegotiables,
    ...profile.brainProtection,
  ];

  int checked = 0;
  for (final habit in allHabits) {
    if (entry.checks[habit.id] == true) {
      checked++;
    }
  }

  final completedTasks = tasks.where((task) => task.isCompleted).length;

  return checked + completedTasks;
});

final streakProvider = FutureProvider<int>((ref) async {
  final profile = HiveService.getProfile();

  if (profile == null) return 0;

  final nonNegIds = profile.nonNegotiables.map((h) => h.id).toList();
  return StreakService.calculateStreak(nonNegIds);
});
