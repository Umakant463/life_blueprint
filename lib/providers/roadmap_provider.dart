import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../models/roadmap_model.dart';
import '../models/roadmap_phase.dart';
import '../models/milestone_item.dart';
import '../services/hive_service.dart';

class RoadmapListNotifier extends StateNotifier<List<RoadmapModel>> {
  RoadmapListNotifier() : super([]) {
    _initAsync();
  }

  Future<void> _initAsync() async {
    try {
      await _loadRoadmaps();
    } catch (e) {
      print('Error loading roadmaps: $e');
    }
  }

  Future<void> _loadRoadmaps() async {
    final roadmaps = await HiveService.getAllRoadmaps();

    if (roadmaps.isEmpty) {
      final defaultRoadmap = _createDefaultRoadmap();
      state = [defaultRoadmap];
      try {
        await HiveService.saveRoadmap(defaultRoadmap);
      } catch (e) {
        debugPrint('Save failed: $e');
        rethrow;
      }
      return;
    }

    final loaded = List<RoadmapModel>.from(roadmaps);
    if (loaded.isNotEmpty && !loaded.any((r) => r.isActive)) {
      loaded[0] = loaded[0].copyWith(isActive: true);
      try {
        await HiveService.saveRoadmap(loaded[0]);
      } catch (e) {
        debugPrint('Save failed: $e');
        rethrow;
      }
    }

    state = loaded;
  }

  RoadmapModel _createDefaultRoadmap() {
    final phases = _createDefaultPhases();
    return RoadmapModel(
      id: const Uuid().v4(),
      title: 'Your Path',
      description: 'Where you are going and how you will get there.',
      phases: phases,
      createdAt: DateTime.now(),
      isActive: true,
    );
  }

  List<RoadmapPhase> _createDefaultPhases() {
    return [
      RoadmapPhase(
        id: const Uuid().v4(),
        title: 'Roots',
        duration: 'Months 1–3',
        goal: 'Build the foundation. Stop the noise. Show up.',
        colorKey: 'blue',
        sortOrder: 0,
        actions: [
          'Book a doctor/psychiatrist appointment',
          'Hold 3 non-negotiables daily',
          'Keep brain dump — park ideas, don\'t chase',
          'No new projects this phase',
        ],
        milestones: [
          MilestoneItem(id: const Uuid().v4(), label: 'First 7-day streak completed'),
          MilestoneItem(id: const Uuid().v4(), label: 'Psychiatrist appointment booked'),
          MilestoneItem(id: const Uuid().v4(), label: 'Brain dump has 10+ ideas'),
          MilestoneItem(id: const Uuid().v4(), label: 'Slept before midnight 5 days in a row'),
        ],
      ),
      RoadmapPhase(
        id: const Uuid().v4(),
        title: 'Growth',
        duration: 'Months 4–9',
        goal: 'One thing gets real momentum.',
        colorKey: 'green',
        sortOrder: 1,
        actions: [
          'Pick ONE project from brain dump',
          'Go deep on ONE skill at work',
          'Return to a sport you used to play',
          'Apply novelty budget rule to projects',
        ],
        milestones: [
          MilestoneItem(id: const Uuid().v4(), label: 'Side project started and running 4 weeks'),
          MilestoneItem(id: const Uuid().v4(), label: 'Promoted or recognized at work'),
          MilestoneItem(id: const Uuid().v4(), label: 'Playing sport consistently 2x/week'),
          MilestoneItem(id: const Uuid().v4(), label: '30-day streak achieved'),
        ],
      ),
      RoadmapPhase(
        id: const Uuid().v4(),
        title: 'Bloom',
        duration: 'Months 10–24',
        goal: 'You start being the person, not trying to be.',
        colorKey: 'amber',
        sortOrder: 2,
        actions: [
          'Compound what Phase 2 built',
          'Build reputation as someone who ships',
          'Eyes open for your unfair advantage',
          'Finances: debt managed, savings started',
        ],
        milestones: [
          MilestoneItem(id: const Uuid().v4(), label: 'Side project generating income'),
          MilestoneItem(id: const Uuid().v4(), label: 'Known at work as someone who ships'),
          MilestoneItem(id: const Uuid().v4(), label: 'Financial goal hit'),
          MilestoneItem(id: const Uuid().v4(), label: '60-day streak achieved'),
        ],
      ),
    ];
  }

  Future<void> addRoadmap(RoadmapModel roadmap) async {
    final wasEmpty = state.isEmpty;
    final hasActive = state.any((r) => r.isActive);
    final updated = [...state, roadmap];
    state = updated;
    try {
      await HiveService.saveRoadmap(roadmap);
    } catch (e) {
      debugPrint('Save failed: $e');
      rethrow;
    }

    if (wasEmpty || !hasActive) {
      await setActive(roadmap.id);
    }
  }

  Future<void> updateRoadmap(RoadmapModel roadmap) async {
    final index = state.indexWhere((r) => r.id == roadmap.id);
    if (index == -1) return;

    final updated = List<RoadmapModel>.from(state);
    updated[index] = roadmap;
    try {
      await HiveService.saveRoadmap(roadmap);
    } catch (e) {
      debugPrint('Save failed: $e');
      rethrow;
    }
    state = [...updated];
  }

  Future<void> deleteRoadmap(String id) async {
    final updated = state.where((r) => r.id != id).toList();
    state = updated;
    try {
      await HiveService.deleteRoadmap(id);
    } catch (e) {
      debugPrint('Delete failed: $e');
      rethrow;
    }
  }

  RoadmapModel? get _activeRoadmap {
    try {
      return state.firstWhere((roadmap) => roadmap.isActive, orElse: () => state.first);
    } catch (e) {
      return state.isNotEmpty ? state.first : null;
    }
  }

  Future<void> _persistRoadmap(RoadmapModel roadmap) async {
    await updateRoadmap(roadmap);
  }

  Future<void> addPhaseToRoadmap(String roadmapId, RoadmapPhase phase) async {
    if (state.isEmpty) {
      await _loadRoadmaps();
    }

    final index = state.indexWhere((r) => r.id == roadmapId);
    if (index == -1) return;
    final targetRoadmap = state[index];

    final newPhase = phase.copyWith(sortOrder: targetRoadmap.phases.length);
    final updatedPhases = [...targetRoadmap.phases, newPhase];
    final updatedRoadmap = targetRoadmap.copyWith(phases: updatedPhases);

    await updateRoadmap(updatedRoadmap);
  }

  Future<void> addPhase(RoadmapPhase phase) async {
    final active = _activeRoadmap;
    if (active == null) return;

    await addPhaseToRoadmap(active.id, phase);
  }

  Future<void> toggleMilestone(String phaseId, String milestoneId) async {
    final active = _activeRoadmap;
    if (active == null) return;

    final phaseIndex = active.phases.indexWhere((p) => p.id == phaseId);
    if (phaseIndex == -1) return;

    final phase = active.phases[phaseIndex];
    final milestoneIndex = phase.milestones.indexWhere((m) => m.id == milestoneId);
    if (milestoneIndex == -1) return;

    final milestone = phase.milestones[milestoneIndex];
    final updatedMilestone = milestone.copyWith(
      isCompleted: !milestone.isCompleted,
      completedAt: milestone.isCompleted ? null : DateTime.now(),
    );

    final updatedMilestones = [...phase.milestones];
    updatedMilestones[milestoneIndex] = updatedMilestone;

    final updatedPhase = phase.copyWith(milestones: updatedMilestones);
    final updatedPhases = [...active.phases];
    updatedPhases[phaseIndex] = updatedPhase;

    final updatedRoadmap = active.copyWith(phases: updatedPhases);
    await _persistRoadmap(updatedRoadmap);
  }

  Future<void> setActive(String id) async {
    final updated = state.map((roadmap) {
      if (roadmap.id == id) {
        final activeRoadmap = roadmap.copyWith(isActive: true);
        try {
          HiveService.saveRoadmap(activeRoadmap);
        } catch (e) {
          debugPrint('Save failed: $e');
          rethrow;
        }
        return activeRoadmap;
      }
      final inactiveRoadmap = roadmap.copyWith(isActive: false);
      try {
        HiveService.saveRoadmap(inactiveRoadmap);
      } catch (e) {
        debugPrint('Save failed: $e');
        rethrow;
      }
      return inactiveRoadmap;
    }).toList();

    state = updated;
  }
}

final roadmapListProvider =
    StateNotifierProvider<RoadmapListNotifier, List<RoadmapModel>>(
        (ref) => RoadmapListNotifier());

final activeRoadmapProvider = Provider<RoadmapModel?>((ref) {
  final roadmaps = ref.watch(roadmapListProvider);
  try {
    return roadmaps.firstWhere((roadmap) => roadmap.isActive, orElse: () => roadmaps.first);
  } catch (e) {
    return roadmaps.isNotEmpty ? roadmaps.first : null;
  }
});

final activeRoadmapPhasesProvider = Provider<List<RoadmapPhase>>((ref) {
  final roadmap = ref.watch(activeRoadmapProvider);
  return roadmap?.phases ?? [];
});

final phaseProgressProvider = Provider<Map<String, double>>((ref) {
  final phases = ref.watch(activeRoadmapPhasesProvider);
  final map = <String, double>{};

  for (final phase in phases) {
    if (phase.milestones.isEmpty) {
      map[phase.id] = 0.0;
    } else {
      final completed = phase.milestones.where((m) => m.isCompleted).length;
      map[phase.id] = completed / phase.milestones.length;
    }
  }

  return map;
});
