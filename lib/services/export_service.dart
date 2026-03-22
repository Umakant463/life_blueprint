import 'dart:convert';
import 'dart:io';

import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../models/brain_dump_item.dart';
import '../models/daily_entry.dart';
import '../models/expense_entry.dart';
import '../models/roadmap_model.dart';
import '../models/user_profile.dart';
import 'hive_service.dart';

class ExportService {
  const ExportService._();

  static Future<void> exportData() async {
    final profile = HiveService.getProfile();
    final dailyEntries = HiveService.getAllDailyEntries();
    final dumpItems = HiveService.getAllDumpItems();
    final expenseEntries = HiveService.getAllExpenseEntries();
    final roadmaps = await HiveService.getAllRoadmaps();

    final exportMap = <String, dynamic>{
      'profile': profile?.toJson(),
      'daily': dailyEntries.map((entry) => entry.toJson()).toList(),
      'dump': dumpItems.map((item) => item.toJson()).toList(),
      'expenses': expenseEntries.map((entry) => entry.toJson()).toList(),
      'roadmaps': roadmaps.map((roadmap) => roadmap.toJson()).toList(),
      'exportedAt': DateTime.now().toIso8601String(),
    };

    final encoded = const JsonEncoder.withIndent('  ').convert(exportMap);
    final docsDir = await getApplicationDocumentsDirectory();
    final stamp = _dateStamp(DateTime.now());
    final file = File('${docsDir.path}/blueprint_backup_$stamp.json');
    await file.writeAsString(encoded);

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path)],
        text: 'Blueprint data backup',
        subject: 'Blueprint Backup',
      ),
    );
  }

  static Future<void> importData(String jsonString) async {
    final parsed = jsonDecode(jsonString);
    if (parsed is! Map<String, dynamic>) {
      throw const FormatException('Invalid backup format');
    }

    final profileBox = Hive.box<UserProfile>(HiveService.profileBoxName);
    final dailyBox = Hive.box<DailyEntry>(HiveService.dailyBoxName);
    final dumpBox = Hive.box<BrainDumpItem>(HiveService.dumpBoxName);
    final expenseBox = Hive.box<ExpenseEntry>(HiveService.expenseBoxName);
    final roadmapBox = Hive.box<RoadmapModel>(HiveService.roadmapBoxName);

    await profileBox.clear();
    await dailyBox.clear();
    await dumpBox.clear();
    await expenseBox.clear();
    await roadmapBox.clear();

    final profileJson = parsed['profile'];
    if (profileJson is Map<String, dynamic>) {
      await profileBox.put(
        HiveService.userProfileKey,
        UserProfile.fromJson(profileJson),
      );
    }

    final dailyJson = _castMapList(parsed['daily']);
    for (final item in dailyJson) {
      final entry = DailyEntry.fromJson(item);
      await dailyBox.put(entry.dateKey, entry);
    }

    final dumpJson = _castMapList(parsed['dump']);
    for (final item in dumpJson) {
      final dumpItem = BrainDumpItem.fromJson(item);
      await dumpBox.put(dumpItem.id, dumpItem);
    }

    final expenseJson = _castMapList(parsed['expenses']);
    for (final item in expenseJson) {
      final expense = ExpenseEntry.fromJson(item);
      await expenseBox.put(expense.id, expense);
    }

    final roadmapJson = _castMapList(parsed['roadmaps']);
    for (final item in roadmapJson) {
      final roadmap = RoadmapModel.fromJson(item);
      await roadmapBox.put(roadmap.id, roadmap);
    }
  }

  static List<Map<String, dynamic>> _castMapList(dynamic value) {
    if (value is! List) return const [];
    return value
        .whereType<Map>()
        .map((entry) => Map<String, dynamic>.from(entry))
        .toList();
  }

  static String _dateStamp(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y$m$d';
  }
}
