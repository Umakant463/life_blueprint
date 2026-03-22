import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter/services.dart';

import '../../models/daily_entry.dart';
import '../../models/user_profile.dart';
import '../../providers/week_provider.dart';
import '../../screens/settings/settings_screen.dart';
import '../../services/hive_service.dart';
import '../../theme/app_colors.dart';

class WeekScreen extends ConsumerWidget {
  const WeekScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = HiveService.getProfile();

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

    final weekStatsAsync = ref.watch(weekStatsProvider);
    final weekEntriesAsync = ref.watch(weekEntriesProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F2),
      body: weekStatsAsync.when(
        data: (weekStats) => Column(
          children: [
            _WeekHeader(profile: profile, weekStats: weekStats),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // === SECTION 1: 28-DAY HEATMAP ===
                    weekEntriesAsync.when(
                      data: (entries) {
                        return _HeatmapSection(
                          entries: entries,
                        profile: profile,
                      );
                    },
                    loading: () => const Center(
                      child: CircularProgressIndicator(),
                    ),
                    error: (err, stack) => Center(
                      child: Text('Error loading week data: $err'),
                    ),
                  ),

                  // === SECTION 2: THIS WEEK SUMMARY ===
                  const SizedBox(height: 16),
                  weekEntriesAsync.when(
                    data: (entries) {
                      return _ThisWeekSummarySection(
                        profile: profile,
                        weekStats: weekStats,
                        entries: entries,
                      );
                    },
                    loading: () => const Center(
                      child: CircularProgressIndicator(),
                    ),
                    error: (err, stack) => Center(
                      child: Text('Error loading week data: $err'),
                    ),
                  ),

                  // === SECTION 3: SUNDAY CHECK-IN ===
                  const SizedBox(height: 16),
                  _SundayCheckInSection(
                    weekStats: weekStats,
                    profile: profile,
                  ),

                  // === SECTION 4: MONTHLY STREAK CARD ===
                  const SizedBox(height: 16),
                  weekEntriesAsync.when(
                    data: (entries) {
                      return _MonthlyStreakCard(
                        weekStats: weekStats,
                        entries: entries,
                        profile: profile,
                      );
                    },
                    loading: () => const Center(
                      child: CircularProgressIndicator(),
                    ),
                    error: (err, stack) => Center(
                      child: Text('Error loading week data: $err'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Error: $error')),
      ),
    );
  }
}

class _WeekHeader extends StatelessWidget {
  final UserProfile profile;
  final WeekStats weekStats;

  const _WeekHeader({
    required this.profile,
    required this.weekStats,
  });

  @override
  Widget build(BuildContext context) {
    final String startOfWeek = DateFormat('MMM dd')
        .format(DateTime.now().subtract(const Duration(days: 6)));
    final String endOfWeek = DateFormat('MMM dd').format(DateTime.now());

    final nameInitial = profile.name.isEmpty
        ? 'B'
        : profile.name.trim().characters.first.toUpperCase();

    return Container(
      color: const Color(0xFF1B2D24),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "steady",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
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
                          nameInitial,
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
              Text(
                "Your Week",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                "$startOfWeek — $endOfWeek",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  color: Colors.white.withOpacity(0.6),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  _StatPill(
                    value: "${weekStats.daysThisWeek}/7",
                    label: "days steady",
                  ),
                  const SizedBox(width: 10),
                  _StatPill(
                    value: "${weekStats.currentStreak}",
                    label: "streak",
                  ),
                  const SizedBox(width: 10),
                  _StatPill(
                    value: "${weekStats.averageScoreThisWeek.toInt()} %",
                    label: "avg score",
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  final String value;
  final String label;

  const _StatPill({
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
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              value,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 10,
                color: Colors.white.withOpacity(0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeatmapSection extends StatefulWidget {
  final Map<String, DailyEntry> entries;
  final UserProfile profile;

  const _HeatmapSection({
    required this.entries,
    required this.profile,
  });

  @override
  State<_HeatmapSection> createState() => _HeatmapSectionState();
}

class _HeatmapSectionState extends State<_HeatmapSection> {
  late int displayMonth;
  late int displayYear;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    displayMonth = now.month;
    displayYear = now.year;
  }

  void _goToPreviousMonth() {
    setState(() {
      if (displayMonth == 1) {
        displayMonth = 12;
        displayYear -= 1;
      } else {
        displayMonth -= 1;
      }
    });
  }

  void _goToNextMonth() {
    setState(() {
      if (displayMonth == 12) {
        displayMonth = 1;
        displayYear += 1;
      } else {
        displayMonth += 1;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final nonNegIds = widget.profile.nonNegotiables.map((h) => h.id).toList();
    final firstDay = DateTime(displayYear, displayMonth, 1);
    final daysInMonth = DateTime(displayYear, displayMonth + 1, 0).day;
    final startWeekday = firstDay.weekday - 1;
    final totalCells = startWeekday + daysInMonth;
    final today = DateTime.now();
    final isCurrentMonth = today.year == displayYear && today.month == displayMonth;
    final monthLabel = DateFormat('MMMM yyyy').format(firstDay);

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
                "Habit Map",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.navy,
                ),
              ),
              const SizedBox.shrink(),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              IconButton(
                onPressed: _goToPreviousMonth,
                icon: const Icon(Icons.chevron_left),
                color: AppColors.navy,
                splashRadius: 18,
              ),
              Expanded(
                child: Text(
                  monthLabel,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.navy,
                  ),
                ),
              ),
              IconButton(
                onPressed: _goToNextMonth,
                icon: const Icon(Icons.chevron_right),
                color: AppColors.navy,
                splashRadius: 18,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: const ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
                .map(
                  (day) => Expanded(
                    child: Text(
                      day,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 10,
                        color: AppColors.textMuted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              crossAxisSpacing: 6,
              mainAxisSpacing: 6,
              childAspectRatio: 1,
            ),
            itemCount: totalCells,
            itemBuilder: (context, index) {
              if (index < startWeekday) {
                return Container(
                  decoration: BoxDecoration(
                    color: const Color(0x00000000),
                    borderRadius: BorderRadius.circular(8),
                  ),
                );
              }

              final day = index - startWeekday + 1;
              final date = DateTime(displayYear, displayMonth, day);
              final dateKey = DateFormat('yyyy-MM-dd').format(date);
              final entry = widget.entries[dateKey];

              Color cellColor = const Color(0xFFF5F7F2);
              bool allNonNegsHit = false;
              int nonNegsHit = 0;

              if (entry != null) {
                for (final id in nonNegIds) {
                  if (entry.checks[id] == true) {
                    nonNegsHit++;
                  }
                }

                if (nonNegsHit == nonNegIds.length && nonNegIds.isNotEmpty) {
                  cellColor = const Color(0xFF1B2D24);
                  allNonNegsHit = true;
                } else if (nonNegsHit > 0) {
                  cellColor = const Color(0xFFC8E6C9);
                } else {
                  cellColor = const Color(0xFFFFEBEE);
                }
              }

              final isToday = isCurrentMonth && date.day == today.day;
              final hasData = entry != null;
              final todayNoData = isToday && !hasData;

              final effectiveColor = todayNoData ? const Color(0xFFE8F5E0) : cellColor;
              final border = isToday
                  ? Border.all(color: const Color(0xFF4CAF82), width: 2)
                  : null;

              final dateTextColor = todayNoData
                  ? const Color(0xFF1B2D24)
                  : allNonNegsHit
                      ? Colors.white
                      : const Color(0xFF6B7A6E);

              final dateTextWeight = todayNoData ? FontWeight.w700 : FontWeight.w600;

              return GestureDetector(
                onTap: () => _showDayDetailBottomSheet(context, date, entry, widget.profile),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  decoration: BoxDecoration(
                    color: effectiveColor,
                    borderRadius: BorderRadius.circular(8),
                    border: border,
                  ),
                  child: Center(
                    child: Text(
                      date.day.toString(),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 10,
                        fontWeight: dateTextWeight,
                        color: dateTextColor,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              _LegendItem(
                  color: Color(0xFF1B2D24), label: "Steady day"),
              SizedBox(width: 16),
              _LegendItem(
                  color: Color(0xFFC8E6C9), label: "Partial"),
              SizedBox(width: 16),
              _LegendItem(
                  color: Color(0xFFFFEBEE), label: "Off day"),
              SizedBox(width: 16),
              _LegendItem(
                  color: Color(0xFFE8F5E0), label: "No data"),
            ],
          ),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({
    required this.color,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 10,
            color: AppColors.textMuted,
          ),
        ),
      ],
    );
  }
}

void _showDayDetailBottomSheet(
    BuildContext context, DateTime date, DailyEntry? entry, UserProfile profile) {
  final nonNegotiables = profile.nonNegotiables;

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    builder: (context) {
      return Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFE2EAE4),
                  borderRadius: BorderRadius.circular(2),
                ),
                margin: const EdgeInsets.only(bottom: 20),
              ),
            ),
            Text(
              DateFormat('EEEE, MMM dd').format(date),
              style: GoogleFonts.plusJakartaSans(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.navy,
              ),
            ),
            const SizedBox(height: 16),
            if (entry == null || entry.checks.isEmpty && entry.mood.isEmpty && entry.note.isEmpty)
              Center(
                child: Text(
                  "No data recorded for this day",
                  style: GoogleFonts.plusJakartaSans(
                    color: AppColors.textMuted,
                    fontSize: 14,
                  ),
                ),
              )
            else ...[
              Text(
                "HABITS",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textMuted,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 8),
              ...
                  nonNegotiables.map(
                    (habit) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Icon(
                            entry.checks[habit.id] == true
                                ? Icons.check_circle
                                : Icons.cancel_outlined,
                            color: entry.checks[habit.id] == true
                                ? const Color(0xFF4CAF82)
                                : const Color(0xFFE53935),
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            habit.label,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              color: AppColors.navy,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              if (entry.mood.isNotEmpty)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 12),
                    Text(
                      "MOOD",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textMuted,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F5E0),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        entry.mood,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.navy,
                        ),
                      ),
                    ),
                  ],
                ),
              if (entry.note.isNotEmpty)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 12),
                    Text(
                      "NOTE",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textMuted,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      entry.note,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        color: AppColors.navy,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
            ],
          ],
        ),
      );
    },
  );
}

class _ThisWeekSummarySection extends StatelessWidget {
  final UserProfile profile;
  final WeekStats weekStats;
  final Map<String, DailyEntry> entries;

  const _ThisWeekSummarySection({
    required this.profile,
    required this.weekStats,
    required this.entries,
  });

  @override
  Widget build(BuildContext context) {
    final nonNegIds = profile.nonNegotiables.map((h) => h.id).toList();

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
          Text(
            "This Week",
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.navy,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Non-negotiables hit",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  color: AppColors.textMuted,
                ),
              ),
              Text(
                "${weekStats.daysThisWeek} / 7 days",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.navy,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: weekStats.daysThisWeek / 7,
              minHeight: 8,
              backgroundColor: const Color(0xFFE8F5E0),
              valueColor: AlwaysStoppedAnimation(
                weekStats.daysThisWeek >= 5
                    ? const Color(0xFF4CAF82)
                    : weekStats.daysThisWeek >= 3
                        ? const Color(0xFF2D5A3D)
                        : const Color(0xFFF4A824),
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Day by day breakdown
          for (int i = 0; i < 7; i++)
            _DaySummaryRow(
              date: DateTime.now().subtract(Duration(days: i)),
              entry: entries[DateFormat('yyyy-MM-dd')
                  .format(DateTime.now().subtract(Duration(days: i)))],
              nonNegIds: nonNegIds,
              showBorder: i < 6,
            ),
        ],
      ),
    );
  }
}

class _DaySummaryRow extends StatelessWidget {
  final DateTime date;
  final DailyEntry? entry;
  final List<String> nonNegIds;
  final bool showBorder;

  const _DaySummaryRow({
    required this.date,
    required this.entry,
    required this.nonNegIds,
    required this.showBorder,
  });

  @override
  Widget build(BuildContext context) {
    final dayAbbrev = DateFormat('EEE').format(date);
    final monthDay = DateFormat('MMM dd').format(date);

    int nonNegsHit = 0;
    if (entry != null) {
      for (final id in nonNegIds) {
        if (entry!.checks[id] == true) {
          nonNegsHit++;
        }
      }
    }

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: showBorder
          ? const BoxDecoration(
              border: Border(bottom: BorderSide(color: Color(0xFFE8F5E0), width: 1)),
            )
          : null,
      child: Row(
        children: [
          SizedBox(
            width: 48,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  dayAbbrev,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy,
                  ),
                ),
                Text(
                  monthDay,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          Row(
            children: nonNegIds
                .map(
                  (id) => Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: entry?.checks[id] == true
                            ? const Color(0xFF1B2D24)
                            : const Color(0xFFE8F5E0),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const Spacer(),
          if (entry != null && entry!.mood.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F5E0),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                entry!.mood,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 10,
                  color: AppColors.textMuted,
                ),
              ),
            ),
          const SizedBox(width: 8),
          Text(
            "$nonNegsHit/${nonNegIds.length}",
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.navy,
            ),
          ),
        ],
      ),
    );
  }
}

class _SundayCheckInSection extends StatelessWidget {
  final WeekStats weekStats;
  final UserProfile profile;

  const _SundayCheckInSection({
    required this.weekStats,
    required this.profile,
  });

  @override
  Widget build(BuildContext context) {
    final lastNote = weekStats.notesThisWeek.isNotEmpty
        ? weekStats.notesThisWeek.last
        : 'No notable events.';

    final missedText = weekStats.daysThisWeek > 0 && weekStats.daysThisWeek < 7
        ? "Slipped ${7 - weekStats.daysThisWeek} day(s). Reset and back on it."
        : "No major misses this week.";

    final autoGeneratedText = """
  Hey — weekly check-in:

  What I did: ${weekStats.daysThisWeek}/7 steady days.
  $lastNote

  What I didn't: $missedText

  Next week: show up. one day at a time.
  """;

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
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Weekly check-in",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy,
                    ),
                  ),
                  Text(
                    "Share with your person",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
              const Icon(
                Icons.share_outlined,
                size: 20,
                color: Color(0xFF2D5A3D),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F7F2),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2EAE4), width: 1),
            ),
            child: Text(
              autoGeneratedText,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                color: AppColors.navy,
                height: 1.7,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.navy,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    fixedSize: const Size.fromHeight(44),
                    elevation: 0,
                  ),
                  onPressed: () {
                    Share.share(autoGeneratedText);
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.share, size: 16, color: Colors.white),
                      const SizedBox(width: 6),
                      Text(
                        "Share",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.navy),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    fixedSize: const Size.fromHeight(44),
                  ),
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: autoGeneratedText));
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Copied to clipboard',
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
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.copy, size: 16, color: AppColors.navy),
                      const SizedBox(width: 6),
                      Text(
                        "Copy",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.navy,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MonthlyStreakCard extends StatelessWidget {
  final WeekStats weekStats;
  final Map<String, DailyEntry> entries;
  final UserProfile profile;

  const _MonthlyStreakCard({
    required this.weekStats,
    required this.entries,
    required this.profile,
  });

  @override
  Widget build(BuildContext context) {
    final nonNegIds = profile.nonNegotiables.map((h) => h.id).toList();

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
                "Current Streak",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.navy,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF3E0),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.local_fire_department,
                        size: 14,
                        color: Color(0xFFF4A824)),
                    const SizedBox(width: 4),
                    Text(
                      "${weekStats.currentStreak} days",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFFF4A824),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                flex: 1,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "${weekStats.currentStreak}",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        color: AppColors.navy,
                      ),
                    ),
                    Text(
                      "current streak",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 1,
                height: 60,
                color: const Color(0xFFE2EAE4),
                margin: const EdgeInsets.symmetric(horizontal: 16),
              ),
              Expanded(
                flex: 1,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Best this month",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      weekStats.bestDay.isNotEmpty ? weekStats.bestDay : 'N/A',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.navy,
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(14, (index) {
              final date = DateTime.now().subtract(Duration(days: 13 - index));
              final dateKey = DateFormat('yyyy-MM-dd').format(date);
              final entry = entries[dateKey];

              Color circleColor = const Color(0xFFE8F5E0); // No entry
              if (entry != null) {
                int nonNegsHit = 0;
                for (final id in nonNegIds) {
                  if (entry.checks[id] == true) {
                    nonNegsHit++;
                  }
                }
                if (nonNegsHit == nonNegIds.length && nonNegIds.isNotEmpty) {
                  circleColor = const Color(0xFF1B2D24); // All nonNegs hit
                } else if (nonNegsHit > 0) {
                  circleColor = const Color(0xFFC8E6C9); // Partial
                }
              }

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Column(
                  children: [
                    Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        color: circleColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      date.day.toString(),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 8,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
