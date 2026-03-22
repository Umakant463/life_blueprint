import 'package:flutter_riverpod/flutter_riverpod.dart';

class OnboardingHabitDraft {
  final String id;
  final String emoji;
  final String label;

  const OnboardingHabitDraft({
    required this.id,
    required this.emoji,
    required this.label,
  });

  OnboardingHabitDraft copyWith({
    String? id,
    String? emoji,
    String? label,
  }) {
    return OnboardingHabitDraft(
      id: id ?? this.id,
      emoji: emoji ?? this.emoji,
      label: label ?? this.label,
    );
  }
}

final onboardingNameProvider = StateProvider<String>((ref) => '');

final onboardingHabitsProvider = StateProvider<List<OnboardingHabitDraft>>((
  ref,
) {
  return const [
    OnboardingHabitDraft(
      id: 'default_1',
      emoji: '😴',
      label: 'Slept and woke on schedule',
    ),
    OnboardingHabitDraft(
      id: 'default_2',
      emoji: '🏃',
      label: 'Moved my body before the day started',
    ),
    OnboardingHabitDraft(
      id: 'default_3',
      emoji: '🏢',
      label: 'Showed up where work happens',
    ),
  ];
});

final onboardingBrainProtectionProvider = StateProvider<List<OnboardingHabitDraft>>((
  ref,
) {
  return const [
    OnboardingHabitDraft(
      id: 'brain_1',
      emoji: '📵',
      label: 'Protect my focus hours',
    ),
    OnboardingHabitDraft(
      id: 'brain_2',
      emoji: '🖥️',
      label: 'Worked at desk, not bed',
    ),
    OnboardingHabitDraft(
      id: 'brain_3',
      emoji: '🧠',
      label: 'Parked new ideas, stayed on task',
    ),
  ];
});
