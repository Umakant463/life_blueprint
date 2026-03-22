import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../models/daily_entry.dart';
import '../services/hive_service.dart';
import '../services/streak_service.dart';

class WeekStats {
  final int daysThisWeek;
  final int totalChecksThisWeek;
  final double averageScoreThisWeek;
  final List<String> notesThisWeek;
  final int currentStreak;
  final String bestDay;

  WeekStats({
    this.daysThisWeek = 0,
    this.totalChecksThisWeek = 0,
    this.averageScoreThisWeek = 0.0,
    this.notesThisWeek = const [],
    this.currentStreak = 0,
    this.bestDay = '',
  });

  WeekStats copyWith({
    int? daysThisWeek,
    int? totalChecksThisWeek,
    double? averageScoreThisWeek,
    List<String>? notesThisWeek,
    int? currentStreak,
    String? bestDay,
  }) {
    return WeekStats(
      daysThisWeek: daysThisWeek ?? this.daysThisWeek,
      totalChecksThisWeek: totalChecksThisWeek ?? this.totalChecksThisWeek,
      averageScoreThisWeek:
          averageScoreThisWeek ?? this.averageScoreThisWeek,
      notesThisWeek: notesThisWeek ?? this.notesThisWeek,
      currentStreak: currentStreak ?? this.currentStreak,
      bestDay: bestDay ?? this.bestDay,
    );
  }
}

final weekEntriesProvider =
    FutureProvider<Map<String, DailyEntry>>((ref) async {
  final allEntries = HiveService.getAllDailyEntries();
  final Map<String, DailyEntry> weekEntries = {};

  for (int i = 0; i < 28; i++) {
    final date = DateTime.now().subtract(Duration(days: i));
    final dateKey = DateFormat('yyyy-MM-dd').format(date);
    final entry = allEntries.firstWhere(
      (e) => e.dateKey == dateKey,
      orElse: () => DailyEntry(dateKey: dateKey, savedAt: DateTime.now()),
    );
    weekEntries[dateKey] = entry;
  }
  return weekEntries;
});

final weekStatsProvider = FutureProvider<WeekStats>((ref) async {
  final entries = await ref.watch(weekEntriesProvider.future);
  final profile = HiveService.getProfile();

  if (profile == null) {
    return WeekStats();
  }

  int daysThisWeek = 0;
  int totalChecksThisWeek = 0;
  double totalScoreThisWeek = 0;
  List<String> notesThisWeek = [];
  int highestScore = -1;
  String bestDay = '';

  final nonNegIds = profile.nonNegotiables.map((h) => h.id).toList();

  for (int i = 0; i < 7; i++) {
    final date = DateTime.now().subtract(Duration(days: i));
    final dateKey = DateFormat('yyyy-MM-dd').format(date);
    final entry = entries[dateKey];

    if (entry != null) {
      int nonNegsHit = 0;
      for (final id in nonNegIds) {
        if (entry.checks[id] == true) {
          nonNegsHit++;
        }
      }

      if (nonNegsHit == nonNegIds.length && nonNegIds.isNotEmpty) {
        daysThisWeek++;
      }
      totalChecksThisWeek += nonNegsHit;
      totalScoreThisWeek += (nonNegsHit / nonNegIds.length);

      if (entry.note.isNotEmpty) {
        notesThisWeek.add(entry.note);
      }

      if (nonNegsHit > highestScore) {
        highestScore = nonNegsHit;
        bestDay = DateFormat('EEEE').format(date);
      }
    }
  }

  final averageScoreThisWeek = daysThisWeek > 0
      ? (totalScoreThisWeek / 7 * 100).roundToDouble()
      : 0.0;

  // Calculate streak for the last 28 days to get the current streak
  final streak = await StreakService.calculateStreak(nonNegIds);

  return WeekStats(
    daysThisWeek: daysThisWeek,
    totalChecksThisWeek: totalChecksThisWeek,
    averageScoreThisWeek: averageScoreThisWeek,
    notesThisWeek: notesThisWeek,
    currentStreak: streak,
    bestDay: bestDay,
  );
});