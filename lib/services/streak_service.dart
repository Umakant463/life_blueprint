import 'package:intl/intl.dart';

import 'hive_service.dart';

class StreakService {
  const StreakService._();

  static Future<int> calculateStreak(List<String> nonNegIds) async {
    if (nonNegIds.isEmpty) return 0;

    final allEntries = HiveService.getAllDailyEntries();
    if (allEntries.isEmpty) return 0;

    int streak = 0;
    DateTime checkDate = DateTime.now().subtract(const Duration(days: 1));

    while (true) {
      final dateKey = DateFormat('yyyy-MM-dd').format(checkDate);
      final entry = HiveService.getDailyEntry(dateKey);

      if (entry == null) {
        break;
      }

      // Check if all non-negotiable habit IDs are completed
      bool allCompleted = true;
      for (final id in nonNegIds) {
        if (entry.checks[id] != true) {
          allCompleted = false;
          break;
        }
      }

      if (!allCompleted) {
        break;
      }

      streak++;
      checkDate = checkDate.subtract(const Duration(days: 1));
    }

    return streak;
  }
}
