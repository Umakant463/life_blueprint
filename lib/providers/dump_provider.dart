import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';

import '../models/brain_dump_item.dart';
import '../services/hive_service.dart';

class DumpNotifier extends StateNotifier<List<BrainDumpItem>> {
  DumpNotifier() : super([]) {
    _loadAll();
  }

  Future<void> _loadAll() async {
    final items = HiveService.getAllDumpItems();
    state = items..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<void> addItem({
    required String text,
    List<String> imagePaths = const [],
    List<String> tags = const [],
  }) async {
    final now = DateTime.now();
    final item = BrainDumpItem(
      id: const Uuid().v4(),
      text: text,
      imagePaths: imagePaths,
      tags: tags,
      monthKey: DateFormat('yyyy-MM').format(now),
      createdAt: now,
    );

    try {
      await HiveService.saveDumpItem(item);
    } catch (e) {
      debugPrint('Save failed: $e');
      rethrow;
    }
    await _loadAll();
  }

  Future<void> deleteItem(String id) async {
    try {
      await HiveService.deleteDumpItem(id);
    } catch (e) {
      debugPrint('Delete failed: $e');
      rethrow;
    }
    await _loadAll();
  }

  Future<void> toggleActedOn(String id) async {
    final item = state.firstWhere((item) => item.id == id);
    final updated = item.copyWith(isActedOn: !item.isActedOn);
    try {
      await HiveService.saveDumpItem(updated);
    } catch (e) {
      debugPrint('Save failed: $e');
      rethrow;
    }
    await _loadAll();
  }

  Future<void> addImageToItem(String id, String imagePath) async {
    final item = state.firstWhere((item) => item.id == id);
    final updated = item.copyWith(imagePaths: [...item.imagePaths, imagePath]);
    try {
      await HiveService.saveDumpItem(updated);
    } catch (e) {
      debugPrint('Save failed: $e');
      rethrow;
    }
    await _loadAll();
  }

  Future<void> updateItem(BrainDumpItem updatedItem) async {
    try {
      await HiveService.saveDumpItem(updatedItem);
    } catch (e) {
      debugPrint('Save failed: $e');
      rethrow;
    }
    await _loadAll();
  }
}

extension BrainDumpItemCopyWith on BrainDumpItem {
  BrainDumpItem copyWith({
    String? id,
    String? text,
    List<String>? imagePaths,
    List<String>? tags,
    String? monthKey,
    String? aiSuggestion,
    bool? isActedOn,
    DateTime? createdAt,
  }) {
    return BrainDumpItem(
      id: id ?? this.id,
      text: text ?? this.text,
      imagePaths: imagePaths ?? this.imagePaths,
      tags: tags ?? this.tags,
      monthKey: monthKey ?? this.monthKey,
      aiSuggestion: aiSuggestion ?? this.aiSuggestion,
      isActedOn: isActedOn ?? this.isActedOn,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

final dumpProvider = StateNotifierProvider<DumpNotifier, List<BrainDumpItem>>(
  (ref) => DumpNotifier(),
);

final dumpByMonthProvider = Provider<Map<String, List<BrainDumpItem>>>((ref) {
  final items = ref.watch(dumpProvider);
  final grouped = <String, List<BrainDumpItem>>{};

  for (final item in items) {
    grouped.putIfAbsent(item.monthKey, () => []).add(item);
  }

  // Sort months descending
  final sortedKeys = grouped.keys.toList()..sort((a, b) => b.compareTo(a));
  final sortedGrouped = <String, List<BrainDumpItem>>{};
  for (final key in sortedKeys) {
    sortedGrouped[key] = grouped[key]!..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  return sortedGrouped;
});

final dumpSearchProvider = StateProvider<String>((ref) => '');

final filteredDumpProvider = Provider<Map<String, List<BrainDumpItem>>>((ref) {
  final grouped = ref.watch(dumpByMonthProvider);
  final searchQuery = ref.watch(dumpSearchProvider).trim().toLowerCase();

  if (searchQuery.isEmpty) {
    return grouped;
  }

  final filtered = <String, List<BrainDumpItem>>{};
  for (final entry in grouped.entries) {
    final filteredItems = entry.value.where((item) {
      final textMatch = item.text.toLowerCase().contains(searchQuery);
      final tagMatch = item.tags.any((tag) => tag.toLowerCase().contains(searchQuery));
      return textMatch || tagMatch;
    }).toList();

    if (filteredItems.isNotEmpty) {
      filtered[entry.key] = filteredItems;
    }
  }

  return filtered;
});