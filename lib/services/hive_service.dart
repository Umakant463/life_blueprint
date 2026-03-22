import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';

import '../models/brain_dump_item.dart';
import '../models/budget_settings.dart';
import '../models/daily_entry.dart';
import '../models/task_item.dart';
import '../models/roadmap_model.dart';
import '../models/expense_entry.dart';
import '../models/habit_item.dart';
import '../models/milestone_item.dart';
import '../models/roadmap_phase.dart';
import '../models/user_profile.dart';

class HiveService {
  const HiveService._();

  static const String profileBoxName = 'profile';
  static const String dailyBoxName = 'daily';
  static const String dumpBoxName = 'dump';
  static const String expenseBoxName = 'expenses';
  static const String budgetBoxName = 'budget';
  static const String taskBoxName = 'tasks';
  static const String roadmapBoxName = 'roadmaps';
  static const String userProfileKey = 'user_profile';

  static Future<void> init() async {
    await Hive.initFlutter();
    _registerAdapters();

    await Hive.openBox<UserProfile>(profileBoxName);
    await Hive.openBox<DailyEntry>(dailyBoxName);
    await Hive.openBox<BrainDumpItem>(dumpBoxName);
    await Hive.openBox<ExpenseEntry>(expenseBoxName);
    await Hive.openBox<BudgetSettings>(budgetBoxName);
    await Hive.openBox<TaskItem>(taskBoxName);
    await Hive.openBox<RoadmapModel>(roadmapBoxName);

    final profile = getProfile();
    final roadmapBox = Hive.box<RoadmapModel>(roadmapBoxName);
    if (roadmapBox.isEmpty && profile != null && profile.roadmapPhases.isNotEmpty) {
      final roadmap = RoadmapModel(
        id: const Uuid().v4(),
        title: 'Default Roadmap',
        description: null,
        phases: profile.roadmapPhases,
        createdAt: DateTime.now(),
        isActive: true,
      );
      await roadmapBox.put(roadmap.id, roadmap);
    }
  }

  static void _registerAdapters() {
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(HabitItemAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(UserProfileAdapter());
    }
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(DailyEntryAdapter());
    }
    if (!Hive.isAdapterRegistered(3)) {
      Hive.registerAdapter(BrainDumpItemAdapter());
    }
    if (!Hive.isAdapterRegistered(4)) {
      Hive.registerAdapter(RoadmapPhaseAdapter());
    }
    if (!Hive.isAdapterRegistered(5)) {
      Hive.registerAdapter(MilestoneItemAdapter());
    }
    if (!Hive.isAdapterRegistered(6)) {
      Hive.registerAdapter(ExpenseEntryAdapter());
    }
    if (!Hive.isAdapterRegistered(7)) {
      Hive.registerAdapter(BudgetSettingsAdapter());
    }
    if (!Hive.isAdapterRegistered(8)) {
      Hive.registerAdapter(TaskItemAdapter());
    }
    if (!Hive.isAdapterRegistered(9)) {
      Hive.registerAdapter(RoadmapModelAdapter());
    }
  }

  static Box<UserProfile> get _profileBox =>
      Hive.box<UserProfile>(profileBoxName);
  static Box<DailyEntry> get _dailyBox => Hive.box<DailyEntry>(dailyBoxName);
  static Box<BrainDumpItem> get _dumpBox =>
      Hive.box<BrainDumpItem>(dumpBoxName);
  static Box<ExpenseEntry> get expenseBox => Hive.box<ExpenseEntry>(expenseBoxName);
  static Box<BudgetSettings> get budgetBox => Hive.box<BudgetSettings>(budgetBoxName);
  static Box<TaskItem> get taskBox => Hive.box<TaskItem>(taskBoxName);
  static Box<RoadmapModel> get roadmapBox => Hive.box<RoadmapModel>(roadmapBoxName);

  static UserProfile? getProfile() => _profileBox.get(userProfileKey);

  static Future<void> saveProfile(UserProfile profile) =>
      _profileBox.put(userProfileKey, profile);

  static Future<void> clearProfile() => _profileBox.delete(userProfileKey);

  static Future<List<TaskItem>> getTasksForDate(String dateKey) async {
    final tasks = taskBox.values
        .where((task) => task.dateKey == dateKey)
        .toList();
    tasks.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return tasks;
  }

  static Future<void> saveTask(TaskItem task) async =>
      await taskBox.put(task.id, task);

  static Future<void> deleteTask(String id) async =>
      await taskBox.delete(id);

  static Future<List<RoadmapModel>> getAllRoadmaps() async {
    final roadmaps = roadmapBox.values.toList();
    roadmaps.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return roadmaps;
  }

  static Future<void> saveRoadmap(RoadmapModel roadmap) async =>
      await roadmapBox.put(roadmap.id, roadmap);

  static Future<void> deleteRoadmap(String id) async =>
      await roadmapBox.delete(id);

  static Future<RoadmapModel?> getActiveRoadmap() async {
    final roadmaps = roadmapBox.values.toList();
    try {
      return roadmaps.firstWhere((roadmap) => roadmap.isActive);
    } catch (e) {
      return roadmaps.isNotEmpty ? roadmaps.first : null;
    }
  }

  static DailyEntry? getDailyEntry(String dateKey) => _dailyBox.get(dateKey);

  static Future<void> saveDailyEntry(DailyEntry entry) =>
      _dailyBox.put(entry.dateKey, entry);

  static List<DailyEntry> getAllDailyEntries() => _dailyBox.values.toList();

  static Future<void> deleteDailyEntry(String dateKey) =>
      _dailyBox.delete(dateKey);

  static BrainDumpItem? getDumpItem(String id) => _dumpBox.get(id);

  static Future<void> saveDumpItem(BrainDumpItem item) =>
      _dumpBox.put(item.id, item);

  static List<BrainDumpItem> getAllDumpItems() => _dumpBox.values.toList();

  static Future<void> deleteDumpItem(String id) => _dumpBox.delete(id);

  static Future<void> saveExpenseEntry(ExpenseEntry entry) =>
      expenseBox.put(entry.id, entry);

  static ExpenseEntry? getExpenseEntry(String id) => expenseBox.get(id);

  static List<ExpenseEntry> getAllExpenseEntries() => expenseBox.values.toList();

  static List<ExpenseEntry> getTodayExpenseEntries() {
    final todayKey = _getTodayKey();
    return expenseBox.values.where((entry) => entry.dateKey == todayKey).toList();
  }

  static Future<void> deleteExpenseEntry(String id) => expenseBox.delete(id);

  static Future<void> saveBudgetSettings(BudgetSettings settings) =>
      budgetBox.put('settings', settings);

  static BudgetSettings getBudgetSettings() =>
      budgetBox.get('settings') ?? const BudgetSettings();

  static String _getTodayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  static Future<void> clearAllData() async {
    await _profileBox.clear();
    await _dailyBox.clear();
    await _dumpBox.clear();
    await expenseBox.clear();
    await budgetBox.clear();
    await taskBox.clear();
    await roadmapBox.clear();
  }
}
