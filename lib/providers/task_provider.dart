import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/task_item.dart';
import '../services/hive_service.dart';

class TaskNotifier extends StateNotifier<List<TaskItem>> {
  TaskNotifier() : super([]) {
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    final today = DateTime.now();
    final dateKey = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
    final tasks = await HiveService.getTasksForDate(dateKey);
    state = tasks;
  }

  Future<void> loadForDate(String dateKey) async {
    final tasks = await HiveService.getTasksForDate(dateKey);
    state = tasks;
  }

  Future<void> addTask(TaskItem task) async {
    await HiveService.saveTask(task);
    state = [...state, task];
  }

  Future<void> updateTask(TaskItem task) async {
    await HiveService.saveTask(task);
    state = state.map((t) => t.id == task.id ? task : t).toList();
  }

  Future<void> deleteTask(String id) async {
    await HiveService.deleteTask(id);
    state = state.where((t) => t.id != id).toList();
  }

  Future<void> toggleComplete(String id) async {
    final taskIndex = state.indexWhere((t) => t.id == id);
    if (taskIndex == -1) return;

    final task = state[taskIndex];
    final updated = task.copyWith(isCompleted: !task.isCompleted);

    await updateTask(updated);
  }
}

final taskListProvider =
    StateNotifierProvider<TaskNotifier, List<TaskItem>>((ref) => TaskNotifier());

final taskProvider = taskListProvider;