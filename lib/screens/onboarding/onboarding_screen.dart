import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../models/habit_item.dart';
import '../../models/user_profile.dart';
import '../../services/hive_service.dart';
import '../../theme/app_colors.dart';
import '../main_shell.dart';
import 'onboarding_state.dart';
import 'step_habits.dart';
import 'step_name.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  late final PageController _pageController;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _goNext() async {
    await _pageController.nextPage(
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _finishOnboarding() async {
    final name = ref.read(onboardingNameProvider).trim();
    final draftHabits = ref
        .read(onboardingHabitsProvider)
        .where((h) => h.label.trim().isNotEmpty)
        .toList();
    final draftBrainHabits = ref
        .read(onboardingBrainProtectionProvider)
        .where((h) => h.label.trim().isNotEmpty)
        .toList();

    if (name.isEmpty || draftHabits.isEmpty) {
      return;
    }

    const uuid = Uuid();
    final habits = draftHabits
        .asMap()
        .entries
        .map(
          (entry) => HabitItem(
            id: uuid.v4(),
            label: entry.value.label.trim(),
            emoji: entry.value.emoji,
            category: 'nonNeg',
            isActive: true,
            sortOrder: entry.key,
          ),
        )
        .toList();

    final brainHabits = draftBrainHabits
        .asMap()
        .entries
        .map(
          (entry) => HabitItem(
            id: uuid.v4(),
            label: entry.value.label.trim(),
            emoji: entry.value.emoji,
            category: 'brain',
            isActive: true,
            sortOrder: entry.key,
          ),
        )
        .toList();

    final profile = UserProfile(
      id: uuid.v4(),
      name: name,
      nonNegotiables: habits,
      brainProtection: brainHabits,
      settings: const {'onboardingDone': true},
      createdAt: DateTime.now(),
    );

    await HiveService.saveProfile(profile);
    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 300),
        pageBuilder: (_, __, ___) => const MainShell(),
        transitionsBuilder: (_, animation, __, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  Future<bool> _onWillPop() async {
    if (_currentPage == 1) {
      await _pageController.previousPage(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
      return false;
    }

    final shouldExit = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Exit onboarding?'),
            content: const Text('Your progress will be kept for this session.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Stay'),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('Exit'),
              ),
            ],
          ),
        ) ??
        false;

    return shouldExit;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        backgroundColor: AppColors.surface,
        body: SafeArea(
          child: PageView(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _currentPage = index;
              });
            },
            children: [
              StepName(onNext: _goNext),
              StepHabits(onStart: _finishOnboarding),
            ],
          ),
        ),
      ),
    );
  }
}
