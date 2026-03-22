import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/habit_item.dart';
import '../../models/task_item.dart';
import '../../models/user_profile.dart';
import '../../providers/daily_provider.dart';
import '../../providers/expense_provider.dart';
import '../../providers/navigation_provider.dart';
import '../../providers/task_provider.dart';
import '../../screens/habits/habits_screen.dart';
import '../../screens/expenses/expense_screen.dart';
import '../../screens/settings/settings_screen.dart';
import '../../theme/app_colors.dart';

class TodayScreen extends ConsumerStatefulWidget {
  const TodayScreen({super.key});

  @override
  ConsumerState<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends ConsumerState<TodayScreen> {
  bool _celebrated = false;
  String? _celebratedDateKey;

  void _maybeShowCelebration({
    required BuildContext context,
    required int checked,
    required int total,
    required String dateKey,
  }) {
    if (_celebratedDateKey != dateKey) {
      _celebrated = false;
      _celebratedDateKey = dateKey;
    }

    final isFullDay = total > 0 && checked == total;
    if (!isFullDay || _celebrated) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _celebrated) return;

      setState(() => _celebrated = true);

      showDialog(
        context: context,
        barrierDismissible: true,
        barrierColor: Colors.black.withValues(alpha: 0.3),
        builder: (_) => Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: const Color(0xFF1B2D24),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text("🌱", style: TextStyle(fontSize: 48)),
                const SizedBox(height: 16),
                Text(
                  "Full day.",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  "That's what steady looks like.",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    color: Colors.white.withValues(alpha: 0.6),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF4CAF82),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      "Keep going →",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      Future.delayed(const Duration(seconds: 3), () {
        if (mounted && Navigator.canPop(context)) {
          Navigator.pop(context);
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider);

    if (profile == null) {
      return Scaffold(
        body: Center(
          child: Text(
            'No profile found',
            style: GoogleFonts.plusJakartaSans(fontSize: 16),
          ),
        ),
      );
    }

    final dailyEntry = ref.watch(dailyProvider);
    final taskList = ref.watch(taskListProvider);
    final todayScore = ref.watch(todayScoreProvider);
    final totalHabits = profile.nonNegotiables.length +
        profile.brainProtection.length +
        taskList.length;

    _maybeShowCelebration(
      context: context,
      checked: todayScore,
      total: totalHabits,
      dateKey: dailyEntry.dateKey,
    );

    final streak = ref.watch(streakProvider).when(
      data: (streak) => streak,
      loading: () => 0,
      error: (_, __) => 0,
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F2),
      body: Column(
        children: [
          _HeaderSection(
            profile: profile,
            streak: streak,
            checked: todayScore,
            total: totalHabits,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SectionHeader(
                    title: 'NON-NEGOTIABLES',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const HabitsScreen(initialTab: 0),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                  ...profile.nonNegotiables.asMap().entries.map((entry) {
                    final index = entry.key;
                    final habit = entry.value;
                    return Column(
                      children: [
                        _HabitCard(
                          habit: habit,
                          isChecked: dailyEntry.checks[habit.id] ?? false,
                          onTap: () {
                            ref.read(dailyProvider.notifier).toggleCheck(habit.id);
                          },
                        ),
                        if (index < profile.nonNegotiables.length - 1)
                          const SizedBox(height: 8),
                      ],
                    );
                  }),
                  const SizedBox(height: 16),
                  _SectionHeader(
                    title: 'BRAIN PROTECTION',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const HabitsScreen(initialTab: 1),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                  if (profile.brainProtection.isEmpty)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ..._defaultBrainProtectionHabits
                            .asMap()
                            .entries
                            .map((entry) {
                          final habit = entry.value;
                          return Column(
                            children: [
                              _HabitCard(
                                habit: habit,
                                isChecked: dailyEntry.checks[habit.id] ?? false,
                                onTap: () {
                                  ref.read(dailyProvider.notifier).toggleCheck(habit.id);
                                },
                              ),
                              if (entry.key <
                                  _defaultBrainProtectionHabits.length - 1)
                                const SizedBox(height: 8),
                            ],
                          );
                        }).toList(),
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const HabitsScreen(initialTab: 1),
                              ),
                            );
                          },
                          child: Text(
                            "Add brain protection habits",
                            style: GoogleFonts.dmSans(
                              fontSize: 13,
                              color: const Color(0xFF2D5A3D),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    )
                  else
                    ...profile.brainProtection.asMap().entries.map((entry) {
                      final index = entry.key;
                      final habit = entry.value;
                      return Column(
                        children: [
                          _HabitCard(
                            habit: habit,
                            isChecked: dailyEntry.checks[habit.id] ?? false,
                            onTap: () {
                              ref.read(dailyProvider.notifier).toggleCheck(habit.id);
                            },
                          ),
                          if (index < profile.brainProtection.length - 1)
                            const SizedBox(height: 8),
                        ],
                      );
                    }),
                  const SizedBox(height: 16),
                  _SectionHeader(
                    title: "TODAY'S TASKS",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const HabitsScreen(initialTab: 2),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                  if (taskList.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.task_alt,
                            color: Color(0xFF2D5A3D),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'No tasks for today. Add some in Tasks screen.',
                              style: GoogleFonts.dmSans(
                                fontSize: 13,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    Column(
                      children: taskList.asMap().entries.map((entry) {
                        final index = entry.key;
                        final task = entry.value;
                        return Column(
                          children: [
                            _TaskCard(
                              task: task,
                              onTap: () {
                                ref.read(taskListProvider.notifier).toggleComplete(task.id);
                              },
                            ),
                            if (index < taskList.length - 1)
                              const SizedBox(height: 8),
                          ],
                        );
                      }).toList(),
                    ),
                  const SizedBox(height: 16),
                  _ScoreCard(
                    checked: todayScore,
                    total: totalHabits,
                  ),
                  const SizedBox(height: 16),
                  const _BudgetSummaryCard(),
                  const SizedBox(height: 16),
                  _SectionHeader(title: 'HOW ARE YOU FEELING?'),
                  const SizedBox(height: 10),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: (profile.moodLabels.isEmpty
                              ? ["Lost", "Low", "Ok", "Focused", "Energised"]
                              : profile.moodLabels)
                          .map((mood) {
                        final isSelected = dailyEntry.mood == mood;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: GestureDetector(
                            onTap: () {
                              ref.read(dailyProvider.notifier).setMood(mood);
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(horizontal: 18),
                              height: 38,
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? _isNegativeMood(mood)
                                        ? const Color(0xFFFFEBEE)
                                        : const Color(0xFFE8F5E0)
                                    : const Color(0xFFEEEEEE),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Center(
                                child: Text(
                                  mood,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: isSelected
                                        ? _isNegativeMood(mood)
                                            ? const Color(0xFFC62828)
                                            : const Color(0xFF1B2D24)
                                        : const Color(0xFF1B2D24),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _SectionHeader(title: 'WHAT HAPPENED TODAY?'),
                  const SizedBox(height: 10),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    padding: const EdgeInsets.all(16),
                    child: TextField(
                      maxLines: null,
                      minLines: 3,
                      onChanged: (value) {
                        ref.read(dailyProvider.notifier).setNote(value);
                      },
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        hintText: 'What actually happened today? One honest line is enough.',
                        hintStyle: GoogleFonts.plusJakartaSans(
                          fontSize: 15,
                          color: AppColors.textMuted,
                        ),
                      ),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 15,
                        color: AppColors.navy,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.navy,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 0,
                      ),
                      onPressed: () async {
                        try {
                          await ref.read(dailyProvider.notifier).saveEntry();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Saved. Keep going. 👊',
                                  style: GoogleFonts.plusJakartaSans(
                                    color: Colors.white,
                                  ),
                                ),
                                backgroundColor: AppColors.navy,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            );
                          }
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  "Couldn't save. Try again."),
                                backgroundColor: Color(0xFFE53935),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          }
                        }
                      },
                      child: Text(
                        'Save today →',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

const List<HabitItem> _defaultBrainProtectionHabits = [
  HabitItem(
    id: 'default_bp_1',
    label: '2 hours of deep work',
    emoji: '🧠',
    category: 'brainProtect',
    isActive: true,
    sortOrder: 0,
  ),
  HabitItem(
    id: 'default_bp_2',
    label: '7 mistake review',
    emoji: '🔍',
    category: 'brainProtect',
    isActive: true,
    sortOrder: 1,
  ),
  HabitItem(
    id: 'default_bp_3',
    label: '10 minutes meditation',
    emoji: '🧘‍♂️',
    category: 'brainProtect',
    isActive: true,
    sortOrder: 2,
  ),
];

class _HeaderSection extends ConsumerWidget {
  final UserProfile profile;
  final int streak;
  final int checked;
  final int total;

  const _HeaderSection({
    required this.profile,
    required this.streak,
    required this.checked,
    required this.total,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final greeting = _getGreeting(profile.name);
    final dayCount = _getDayNumber(profile.createdAt);

    return Container(
      color: const Color(0xFF1B2D24),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ROW 1: App name + Avatar
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () {
                      ref.read(currentTabProvider.notifier).state = 0;
                    },
                    child: Text(
                      "steady",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SettingsScreen()),
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withOpacity(0.4),
                          width: 2,
                        ),
                      ),
                      child: CircleAvatar(
                        radius: 20,
                        backgroundColor: Colors.white,
                        child: Text(
                          profile.name.isEmpty
                              ? 'B'
                              : profile.name[0].toUpperCase(),
                          style: const TextStyle(
                            color: Color(0xFF1B2D24),
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // ROW 2: Greeting
              Text(
                greeting,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),

              const SizedBox(height: 4),

              // ROW 3: Day count
              Text(
                "Day $dayCount · keep going.",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  color: Colors.white.withOpacity(0.6),
                ),
              ),

              const SizedBox(height: 20),

              // ROW 4: Metric cards row
              Row(
                children: [
                  _MetricCard(
                    icon: Icons.local_fire_department,
                    iconColor: const Color(0xFF4CAF82),
                    value: "$streak",
                    label: "streak",
                  ),
                  const SizedBox(width: 10),
                  _MetricCard(
                    icon: Icons.check_circle_outline,
                    iconColor: const Color(0xFF4CAF82),
                    value: "$checked/$total",
                    label: "today",
                  ),
                  const SizedBox(width: 10),
                  _MetricCard(
                    icon: Icons.calendar_today_outlined,
                    iconColor: const Color(0xFF4CAF82),
                    value: "0/7", // TODO: implement week count
                    label: "this week",
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getGreeting(String name) {
    final hour = DateTime.now().hour;
    final displayName = name.isEmpty ? 'there' : name.split(' ').first;

    if (hour >= 5 && hour < 12) {
      return 'Morning, $displayName.';
    } else if (hour >= 12 && hour < 17) {
      return 'Afternoon, $displayName.';
    } else {
      return 'Evening, $displayName.';
    }
  }

  int _getDayNumber(DateTime createdAt) {
    return DateTime.now().difference(createdAt).inDays + 1;
  }
}

bool _isNegativeMood(String mood) {
  final normalized = mood.toLowerCase().trim();
  return normalized == 'lost' || normalized == 'depressed' || normalized == 'low';
}

class _MetricCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;

  const _MetricCard({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.12),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Colors.white.withOpacity(0.15),
            width: 1,
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: iconColor,
            ),
            const SizedBox(height: 6),
            Text(
              value,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: GoogleFonts.dmSans(
                fontSize: 11,
                color: Colors.white.withOpacity(0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onTap;

  const _SectionHeader({
    required this.title,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (onTap == null) {
      return Text(
        title,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: const Color(0xFF6B7A6E),
          letterSpacing: 1.5,
        ),
      );
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF2D5A3D),
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(width: 6),
          const Icon(
            Icons.arrow_forward_ios,
            size: 12,
            color: Color(0xFF2D5A3D),
          ),
        ],
      ),
    );
  }
}

class _ScoreCard extends StatelessWidget {
  final int checked;
  final int total;

  const _ScoreCard({
    required this.checked,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final percentage = total == 0 ? 0.0 : checked / total;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1B2D24).withOpacity(0.06),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Today's Score",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.navy,
                ),
              ),
              Text(
                '$checked/$total',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.navy,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: percentage),
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeOutCubic,
            builder: (context, value, child) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  minHeight: 8,
                  value: value,
                  backgroundColor: const Color(0xFFE2EAE4),
                  valueColor: AlwaysStoppedAnimation(
                    _getScoreColor(percentage),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 8),
          Text(
            _getMotivationalMessage(checked, total),
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              fontStyle: FontStyle.italic,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  Color _getScoreColor(double percentage) {
    if (percentage == 0) return const Color(0xFFE53935);
    if (percentage <= 0.3) return const Color(0xFFE53935);
    if (percentage <= 0.6) return const Color(0xFFF4A824);
    if (percentage < 1.0) return const Color(0xFF2D5A3D);
    return const Color(0xFF4CAF82);
  }

  String _getMotivationalMessage(int checked, int total) {
    if (total == 0) return "One thing. That's enough to start.";
    if (checked == 0) return "One thing. That's enough to start.";
    if (checked <= 2) return 'You showed up. Keep going.';
    if (checked == (total / 2).ceil()) {
      return 'Halfway. The hardest part is done.';
    }
    if (checked == total - 1) return 'Almost. One more thing.';
    if (checked == total) return "Full day. That's what steady looks like.";
    return 'You\'re doing great. Keep going.';
  }
}

class _BudgetSummaryCard extends ConsumerWidget {
  const _BudgetSummaryCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final todayTotal = ref.watch(todayTotalProvider);
    final budgetSettings = ref.watch(budgetProvider);

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const ExpenseScreen()),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: const Color(0xFFE2EAE4),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF1B2D24).withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.account_balance_wallet_outlined,
                      size: 18,
                      color: const Color(0xFF2D5A3D),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      "Daily Budget",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.navy,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ],
                ),
                Text(
                  "${budgetSettings.currency}${todayTotal.toStringAsFixed(0)} / ${budgetSettings.currency}${budgetSettings.dailyBudget.toStringAsFixed(0)}",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1B2D24),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: (todayTotal / budgetSettings.dailyBudget).clamp(0, 1),
                minHeight: 6,
                backgroundColor: const Color(0xFFE2EAE4),
                valueColor: AlwaysStoppedAnimation(
                  const Color(0xFF4CAF82),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "${budgetSettings.currency}${(budgetSettings.dailyBudget - todayTotal).toStringAsFixed(0)} remaining",
                  style: GoogleFonts.dmSans(
                    fontSize: 12,
                    color: AppColors.textMuted,
                  ),
                ),
                Row(
                  children: [
                    Text(
                      "View details",
                      style: GoogleFonts.dmSans(
                        fontSize: 12,
                        color: const Color(0xFF4CAF82),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.chevron_right,
                      size: 16,
                      color: const Color(0xFF2D5A3D),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  final TaskItem task;
  final VoidCallback onTap;

  const _TaskCard({
    required this.task,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      decoration: BoxDecoration(
        color: task.isCompleted ? const Color(0xFFE8F5E0) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: task.isCompleted
              ? const Color(0xFF1B2D24).withOpacity(0.2)
              : const Color(0xFFE2EAE4),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1B2D24).withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: GestureDetector(
          onTap: () {
            HapticFeedback.vibrate();
            onTap();
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: task.isCompleted
                  ? const Color(0xFF1B2D24)
                  : Colors.transparent,
              border: Border.all(
                color: task.isCompleted
                    ? const Color(0xFF1B2D24)
                    : const Color(0xFFE2EAE4),
                width: 2,
              ),
            ),
            child: task.isCompleted
                ? const Icon(
                    Icons.check,
                    size: 16,
                    color: Colors.white,
                  )
                : null,
          ),
        ),
        title: Text(
          task.emoji != null ? '${task.emoji}  ${task.label}' : task.label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: task.isCompleted
                ? const Color(0xFF6B7A6E)
                : const Color(0xFF1B2D24),
            decoration: task.isCompleted
                ? TextDecoration.lineThrough
                : TextDecoration.none,
          ),
        ),
      ),
    );
  }
}

class _HabitCard extends ConsumerWidget {
  final HabitItem habit;
  final bool isChecked;
  final VoidCallback onTap;

  const _HabitCard({
    required this.habit,
    required this.isChecked,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      decoration: BoxDecoration(
        color: isChecked ? const Color(0xFFE8F5E0) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isChecked
              ? const Color(0xFF1B2D24).withOpacity(0.2)
              : const Color(0xFFE2EAE4),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1B2D24).withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isChecked ? const Color(0xFF1B2D24) : Colors.transparent,
              border: Border.all(
                color: isChecked
                    ? const Color(0xFF1B2D24)
                    : const Color(0xFFE2EAE4),
                width: 2,
              ),
            ),
            child: isChecked
                ? const Icon(
                    Icons.check,
                    size: 16,
                    color: Colors.white,
                  )
                : null,
          ),
        ),
        title: AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 200),
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color:
                isChecked ? const Color(0xFF6B7A6E) : const Color(0xFF1B2D24),
            decoration:
                isChecked ? TextDecoration.lineThrough : TextDecoration.none,
          ),
          child: Text(
            habit.emoji != null
                ? '${habit.emoji}  ${habit.label}'
                : habit.label,
          ),
        ),
      ),
    );
  }
}
