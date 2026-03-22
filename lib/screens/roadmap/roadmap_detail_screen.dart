import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../models/milestone_item.dart';
import '../../models/roadmap_model.dart';
import '../../models/roadmap_phase.dart';
import '../../providers/roadmap_provider.dart';
import '../../screens/settings/settings_screen.dart';
import '../../services/hive_service.dart';
import '../../theme/app_colors.dart';

Color _phaseColor(String colorKey) {
  switch (colorKey) {
    case 'blue':
      return const Color(0xFF2D5A3D);
    case 'green':
      return const Color(0xFF4CAF82);
    case 'amber':
      return const Color(0xFFF4A824);
    case 'red':
      return const Color(0xFFE53935);
    case 'purple':
      return const Color(0xFF7C3AED);
    default:
      return const Color(0xFF2D5A3D);
  }
}

class RoadmapDetailScreen extends ConsumerWidget {
  final RoadmapModel roadmap;

  const RoadmapDetailScreen({super.key, required this.roadmap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roadmaps = ref.watch(roadmapListProvider);
    final currentRoadmap = roadmaps.where((r) => r.id == roadmap.id).isNotEmpty
        ? roadmaps.firstWhere((r) => r.id == roadmap.id)
        : roadmap;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F2),
      body: Column(
        children: [
          _RoadmapHeader(roadmap: currentRoadmap),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 100),
              child: _RoadmapContent(roadmap: currentRoadmap),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoadmapHeader extends ConsumerWidget {
  final RoadmapModel roadmap;

  const _RoadmapHeader({required this.roadmap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final phases = roadmap.phases;
    final profile = HiveService.getProfile();
    ref.watch(phaseProgressProvider);

    // Calculate overall progress
    double totalProgress = 0.0;
    int totalMilestones = 0;
    int completedMilestones = 0;

    for (final phase in phases) {
      totalMilestones += phase.milestones.length;
      completedMilestones += phase.milestones.where((m) => m.isCompleted).length;
    }

    if (totalMilestones > 0) {
      totalProgress = completedMilestones / totalMilestones;
    }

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
                        backgroundColor: Colors.white,
                        child: Text(
                          (profile?.name ?? '').isEmpty
                              ? 'B'
                              : profile!.name[0].toUpperCase(),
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
                "Your Path",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                "Where you are going and how you will get there.",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  color: Colors.white.withValues(alpha: 0.6),
                ),
              ),
              const SizedBox(height: 20),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Overall Progress",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          color: Colors.white.withValues(alpha: 0.7),
                        ),
                      ),
                      Text(
                        "${(totalProgress * 100).toInt()}%",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          color: Colors.white.withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: totalProgress,
                      minHeight: 6,
                      backgroundColor: Colors.white.withValues(alpha: 0.2),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Color(0xFF4CAF82),
                      ),
                    ),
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

class _RoadmapContent extends ConsumerWidget {
  final RoadmapModel roadmap;

  const _RoadmapContent({required this.roadmap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final phases = roadmap.phases;
    final phaseProgress = ref.watch(phaseProgressProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ...phases.map((phase) {
          final progress = phaseProgress[phase.id] ?? 0.0;
          return Column(
            children: [
              _PhaseCard(phase: phase, progress: progress, roadmap: roadmap),
              const SizedBox(height: 16),
            ],
          );
        }),
        GestureDetector(
          onTap: () => _showAddPhaseSheet(context, ref, roadmap.id),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: const Color(0xFFE2EAE4),
                width: 1.5,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.add_circle_outline,
                  size: 22,
                  color: Color(0xFF2D5A3D),
                ),
                const SizedBox(width: 10),
                Text(
                  "+ Add a new chapter",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF2D5A3D),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF1B2D24), Color(0xFF1B2D24)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.bolt,
                    size: 20,
                    color: Color(0xFFF4A824),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    "YOUR EDGE",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Colors.white.withValues(alpha: 0.7),
                      letterSpacing: 1.5,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                "You sit at the intersection of construction knowledge + software dev + business sense + people management. This exact combination is rare. Use it.",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  color: Colors.white,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: () {
                  // Show edit sheet
                },
                child: Row(
                  children: [
                    Icon(
                      Icons.edit_outlined,
                      size: 14,
                      color: Colors.white.withValues(alpha: 0.5),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      "Tap to personalise",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        color: Colors.white.withValues(alpha: 0.5),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showAddPhaseSheet(BuildContext context, WidgetRef ref, String roadmapId) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      builder: (context) => _AddPhaseSheet(ref: ref, roadmapId: roadmapId),
    );
  }
}

class _PhaseCard extends StatefulWidget {
  final RoadmapPhase phase;
  final double progress;
  final RoadmapModel roadmap;

  const _PhaseCard({required this.phase, required this.progress, required this.roadmap});

  @override
  State<_PhaseCard> createState() => _PhaseCardState();
}

class _PhaseCardState extends State<_PhaseCard>
    with SingleTickerProviderStateMixin {
  late bool isExpanded;
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    // First phase (index 0) is expanded by default
    isExpanded = widget.phase.sortOrder == 0;
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    if (isExpanded) {
      _animationController.forward();
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final completed = widget.phase.milestones.where((m) => m.isCompleted).length;
    final total = widget.phase.milestones.length;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _phaseColor(widget.phase.colorKey).withValues(alpha: 0.3),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1B2D24).withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () {
              setState(() {
                isExpanded = !isExpanded;
                if (isExpanded) {
                  _animationController.forward();
                } else {
                  _animationController.reverse();
                }
              });
            },
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: _phaseColor(widget.phase.colorKey)
                          .withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(
                        "${widget.phase.sortOrder + 1}",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: _phaseColor(widget.phase.colorKey),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.phase.title,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.navy,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          widget.phase.duration,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 36,
                        height: 36,
                        child: CircularProgressIndicator(
                          value: widget.progress,
                          strokeWidth: 3,
                          backgroundColor: const Color(0xFFE8F5E0),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            _phaseColor(widget.phase.colorKey),
                          ),
                        ),
                      ),
                      Text(
                        "${(widget.progress * 100).round()}%",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: AppColors.navy,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: () => _showEditPhaseSheet(context, widget.phase, widget.roadmap),
                    icon: Icon(
                      Icons.edit_outlined,
                      size: 18,
                      color: AppColors.textMuted,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  const SizedBox(width: 8),
                  AnimatedRotation(
                    turns: isExpanded ? 0.5 : 0.0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      Icons.keyboard_arrow_down,
                      size: 20,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: LinearProgressIndicator(
                      value: widget.progress,
                      minHeight: 4,
                      backgroundColor: const Color(0xFFE8F5E0),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        _phaseColor(widget.phase.colorKey),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  "$completed/$total",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 250),
            firstChild: const SizedBox.shrink(),
            secondChild: _PhaseExpandedContent(phase: widget.phase),
            crossFadeState: isExpanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
          ),
        ],
      ),
    );
  }
}

class _PhaseExpandedContent extends ConsumerWidget {
  final RoadmapPhase phase;

  const _PhaseExpandedContent({required this.phase});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final completed = phase.milestones.where((m) => m.isCompleted).length;
    final total = phase.milestones.length;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 1,
            color: const Color(0xFFE8F5E0),
            margin: const EdgeInsets.only(bottom: 16),
          ),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: _phaseColor(phase.colorKey).withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _phaseColor(phase.colorKey).withValues(alpha: 0.2),
                width: 1,
              ),
            ),
            margin: const EdgeInsets.only(bottom: 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.flag_outlined,
                  size: 16,
                  color: _phaseColor(phase.colorKey),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    phase.goal,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      color: const Color(0xFF1B2D24),
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Text(
            "ACTIONS",
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.textMuted,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 10),
          ...phase.actions.map((action) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(3),
                      color: _phaseColor(phase.colorKey),
                    ),
                    margin: const EdgeInsets.only(top: 5),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      action,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        color: AppColors.navy,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "MILESTONES",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textMuted,
                  letterSpacing: 1.5,
                ),
              ),
              Text(
                "$completed/$total done",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...phase.milestones.map((milestone) {
            return GestureDetector(
              onTap: () {
                ref.read(roadmapListProvider.notifier).toggleMilestone(
                      phase.id,
                      milestone.id,
                    );
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: milestone.isCompleted
                      ? _phaseColor(phase.colorKey).withValues(alpha: 0.08)
                      : const Color(0xFFF5F7F2),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: milestone.isCompleted
                        ? _phaseColor(phase.colorKey).withValues(alpha: 0.3)
                        : const Color(0xFFE2EAE4),
                    width: 1,
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(11),
                        color: milestone.isCompleted
                            ? _phaseColor(phase.colorKey)
                            : Colors.transparent,
                        border: milestone.isCompleted
                            ? null
                            : Border.all(
                                color: const Color(0xFFE2EAE4),
                                width: 2,
                              ),
                      ),
                      child: milestone.isCompleted
                          ? const Icon(
                              Icons.check,
                              size: 14,
                              color: Colors.white,
                            )
                          : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AnimatedDefaultTextStyle(
                            duration: const Duration(milliseconds: 200),
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: milestone.isCompleted
                                  ? const Color(0xFF6B7A6E)
                                  : AppColors.navy,
                              decoration: milestone.isCompleted
                                  ? TextDecoration.lineThrough
                                  : TextDecoration.none,
                            ),
                            child: Text(milestone.label),
                          ),
                          if (milestone.isCompleted &&
                              milestone.completedAt != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Text(
                                "Completed ${DateFormat('MMM d, yyyy').format(milestone.completedAt!)}",
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 10,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _AddPhaseSheet extends ConsumerStatefulWidget {
  final WidgetRef ref;
  final String roadmapId;

  const _AddPhaseSheet({required this.ref, required this.roadmapId});

  @override
  ConsumerState<_AddPhaseSheet> createState() => _AddPhaseSheetState();
}

class _AddPhaseSheetState extends ConsumerState<_AddPhaseSheet> {
  final titleController = TextEditingController();
  final durationController = TextEditingController();
  final goalController = TextEditingController();
  final List<TextEditingController> actionControllers = [];
  final List<TextEditingController> milestoneControllers = [];
  String selectedColor = 'blue';

  void _onFormChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void initState() {
    super.initState();
    titleController.addListener(_onFormChanged);
    durationController.addListener(_onFormChanged);
    goalController.addListener(_onFormChanged);
    actionControllers.add(TextEditingController());
    milestoneControllers.add(TextEditingController());
  }

  @override
  void dispose() {
    titleController.removeListener(_onFormChanged);
    durationController.removeListener(_onFormChanged);
    goalController.removeListener(_onFormChanged);
    titleController.dispose();
    durationController.dispose();
    goalController.dispose();
    for (final c in actionControllers) {
      c.dispose();
    }
    for (final c in milestoneControllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final canSave = titleController.text.trim().isNotEmpty;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        padding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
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
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "New Phase",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.navy,
                ),
              ),
              const SizedBox(height: 20),
              _SheetTextField(
                label: "Phase title",
                hint: "e.g. Foundation",
                controller: titleController,
              ),
              const SizedBox(height: 12),
              _SheetTextField(
                label: "Duration",
                hint: "e.g. Months 1-3",
                controller: durationController,
              ),
              const SizedBox(height: 12),
              _SheetTextField(
                label: "Goal",
                hint: "What does success look like?",
                controller: goalController,
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              Text(
                "COLOR",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textMuted,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  for (final colorKey in ['blue', 'green', 'amber', 'red', 'purple'])
                    Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            selectedColor = colorKey;
                          });
                        },
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            color: _phaseColor(colorKey),
                            border: selectedColor == colorKey
                                ? Border.all(
                                    color: Colors.white,
                                    width: 3,
                                  )
                                : null,
                            boxShadow: selectedColor == colorKey
                                ? [
                                    BoxShadow(
                                      color: _phaseColor(colorKey)
                                          .withValues(alpha: 0.4),
                                      blurRadius: 8,
                                      spreadRadius: 2,
                                    ),
                                  ]
                                : null,
                          ),
                          child: selectedColor == colorKey
                              ? const Icon(
                                  Icons.check,
                                  size: 16,
                                  color: Colors.white,
                                )
                              : null,
                        ),
                      ),
                    ),
                ],
              ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "ACTIONS",
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF6B7A6E),
                        letterSpacing: 1.5,
                      ),
                    ),
                    TextButton.icon(
                      icon: const Icon(
                        Icons.add,
                        size: 16,
                        color: Color(0xFF2D5A3D),
                      ),
                      label: const Text(
                        "Add",
                        style: TextStyle(
                          color: Color(0xFF2D5A3D),
                          fontSize: 12,
                        ),
                      ),
                      onPressed: () => setState(
                        () => actionControllers.add(TextEditingController()),
                      ),
                    ),
                  ],
                ),
                ...actionControllers.asMap().entries.map(
                  (e) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.drag_handle,
                          size: 18,
                          color: Color(0xFF6B7A6E),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: e.value,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Color(0xFF1B2D24),
                            ),
                            decoration: InputDecoration(
                              hintText: "e.g. Wake up by 7am",
                              hintStyle: const TextStyle(
                                color: Color(0xFF9E9E9E),
                              ),
                              filled: true,
                              fillColor: const Color(0xFFF5F7F2),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide.none,
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.close,
                            size: 16,
                            color: Color(0xFF6B7A6E),
                          ),
                          onPressed: () => setState(
                            () {
                              final controller = actionControllers.removeAt(e.key);
                              controller.dispose();
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ).toList(),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "MILESTONES",
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF6B7A6E),
                        letterSpacing: 1.5,
                      ),
                    ),
                    TextButton.icon(
                      icon: const Icon(
                        Icons.add,
                        size: 16,
                        color: Color(0xFF2D5A3D),
                      ),
                      label: const Text(
                        "Add",
                        style: TextStyle(
                          color: Color(0xFF2D5A3D),
                          fontSize: 12,
                        ),
                      ),
                      onPressed: () => setState(
                        () => milestoneControllers.add(TextEditingController()),
                      ),
                    ),
                  ],
                ),
                ...milestoneControllers.asMap().entries.map(
                  (e) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.flag_outlined,
                          size: 18,
                          color: Color(0xFF6B7A6E),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: e.value,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Color(0xFF1B2D24),
                            ),
                            decoration: InputDecoration(
                              hintText: "e.g. Complete 7-day streak",
                              hintStyle: const TextStyle(
                                color: Color(0xFF9E9E9E),
                              ),
                              filled: true,
                              fillColor: const Color(0xFFF5F7F2),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide.none,
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.close,
                            size: 16,
                            color: Color(0xFF6B7A6E),
                          ),
                          onPressed: () => setState(
                            () {
                              final controller = milestoneControllers.removeAt(e.key);
                              controller.dispose();
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ).toList(),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.navy,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: canSave
                      ? () async {
                          const uuid = Uuid();
                          final newPhase = RoadmapPhase(
                            id: uuid.v4(),
                            title: titleController.text.trim(),
                            duration: durationController.text.trim(),
                            goal: goalController.text.trim(),
                            colorKey: selectedColor,
                            sortOrder: 0,
                            actions: actionControllers
                                .map((c) => c.text.trim())
                                .where((t) => t.isNotEmpty)
                                .toList(),
                            milestones: milestoneControllers
                                .map(
                                  (c) => MilestoneItem(
                                    id: const Uuid().v4(),
                                    label: c.text.trim(),
                                    isCompleted: false,
                                    completedAt: null,
                                  ),
                                )
                                .where((m) => m.label.isNotEmpty)
                                .toList(),
                          );
                          await widget.ref
                              .read(roadmapListProvider.notifier)
                              .addPhaseToRoadmap(widget.roadmapId, newPhase);
                          widget.ref.invalidate(roadmapListProvider);
                          widget.ref.invalidate(activeRoadmapProvider);
                          if (!mounted) return;
                          Navigator.of(context).pop();
                        }
                      : null,
                  child: Text(
                    "Add Phase",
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
  }
}

class _SheetTextField extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final int maxLines;

  const _SheetTextField({
    required this.label,
    required this.hint,
    required this.controller,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: AppColors.textMuted,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          maxLines: maxLines,
          minLines: maxLines == 1 ? 1 : maxLines,
          cursorColor: const Color(0xFF1B2D24),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: GoogleFonts.plusJakartaSans(
              color: const Color(0xFF1B2D24).withOpacity(0.55),
            ),
            filled: true,
            fillColor: const Color(0xFFF5F7F2),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(
                color: AppColors.navy,
                width: 1.5,
              ),
            ),
            contentPadding: const EdgeInsets.all(14),
          ),
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            color: const Color(0xFF1B2D24),
          ),
        ),
      ],
    );
  }
}

void _showEditPhaseSheet(BuildContext context, RoadmapPhase phase, RoadmapModel roadmap) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    builder: (context) => _EditPhaseSheet(phase: phase, roadmap: roadmap),
  );
}

class _EditPhaseSheet extends ConsumerStatefulWidget {
  final RoadmapPhase phase;
  final RoadmapModel roadmap;

  const _EditPhaseSheet({required this.phase, required this.roadmap});

  @override
  _EditPhaseSheetState createState() => _EditPhaseSheetState();
}

class _EditPhaseSheetState extends ConsumerState<_EditPhaseSheet> {
  late final TextEditingController _titleController;
  late final TextEditingController _durationController;
  late final TextEditingController _goalController;
  late List<TextEditingController> _actionControllers;
  late String _selectedColor;
  late List<TextEditingController> _milestoneControllers;

  final List<String> _colorOptions = ['blue', 'green', 'amber', 'red', 'purple'];

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.phase.title);
    _durationController = TextEditingController(text: widget.phase.duration);
    _goalController = TextEditingController(text: widget.phase.goal);
    _actionControllers = widget.phase.actions
        .map((action) => TextEditingController(text: action))
        .toList();
    _selectedColor = widget.phase.colorKey;
    _milestoneControllers = widget.phase.milestones
      .where((milestone) => !milestone.isCompleted)
        .map((milestone) => TextEditingController(text: milestone.label))
        .toList();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _durationController.dispose();
    _goalController.dispose();
    for (final controller in _actionControllers) {
      controller.dispose();
    }
    for (final controller in _milestoneControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: FractionallySizedBox(
        heightFactor: 0.9,
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.max,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Edit Phase",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                  color: AppColors.textMuted,
                ),
              ],
            ),
            const SizedBox(height: 20),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                  TextField(
                    controller: _titleController,
                    cursorColor: const Color(0xFF1B2D24),
                    decoration: InputDecoration(
                      labelText: "Phase Title",
                      hintText: "Enter phase title",
                      labelStyle: GoogleFonts.plusJakartaSans(
                        color: const Color(0xFF1B2D24),
                      ),
                      hintStyle: GoogleFonts.plusJakartaSans(
                        color: const Color(0xFF1B2D24).withOpacity(0.55),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: const Color(0xFFF5F7F2),
                    ),
                    style: GoogleFonts.plusJakartaSans(
                      color: const Color(0xFF1B2D24),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _durationController,
                    cursorColor: const Color(0xFF1B2D24),
                    decoration: InputDecoration(
                      labelText: "Duration",
                      hintText: "e.g., 3 months, Q1 2024",
                      labelStyle: GoogleFonts.plusJakartaSans(
                        color: const Color(0xFF1B2D24),
                      ),
                      hintStyle: GoogleFonts.plusJakartaSans(
                        color: const Color(0xFF1B2D24).withOpacity(0.55),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: const Color(0xFFF5F7F2),
                    ),
                    style: GoogleFonts.plusJakartaSans(
                      color: const Color(0xFF1B2D24),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _goalController,
                    maxLines: 2,
                    cursorColor: const Color(0xFF1B2D24),
                    decoration: InputDecoration(
                      labelText: "Goal",
                      hintText: "What do you want to achieve?",
                      labelStyle: GoogleFonts.plusJakartaSans(
                        color: const Color(0xFF1B2D24),
                      ),
                      hintStyle: GoogleFonts.plusJakartaSans(
                        color: const Color(0xFF1B2D24).withOpacity(0.55),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: const Color(0xFFF5F7F2),
                    ),
                    style: GoogleFonts.plusJakartaSans(
                      color: const Color(0xFF1B2D24),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Actions",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.navy,
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          setState(() {
                            _actionControllers.add(TextEditingController());
                          });
                        },
                        icon: const Icon(Icons.add),
                        color: const Color(0xFF2D5A3D),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ReorderableListView(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    onReorder: (oldIndex, newIndex) {
                      setState(() {
                        if (newIndex > oldIndex) {
                          newIndex -= 1;
                        }
                        final item = _actionControllers.removeAt(oldIndex);
                        _actionControllers.insert(newIndex, item);
                      });
                    },
                    children: _actionControllers.asMap().entries.map((entry) {
                      final index = entry.key;
                      final controller = entry.value;
                      return Padding(
                        key: ValueKey(controller),
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.drag_handle,
                              color: Color(0xFF6B7A6E),
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextField(
                                controller: controller,
                                cursorColor: const Color(0xFF1B2D24),
                                decoration: InputDecoration(
                                  hintText: "Action ${index + 1}",
                                  hintStyle: GoogleFonts.plusJakartaSans(
                                    color: const Color(0xFF1B2D24).withOpacity(0.55),
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  filled: true,
                                  fillColor: const Color(0xFFF5F7F2),
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                ),
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 14,
                                  color: const Color(0xFF1B2D24),
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close, size: 16),
                              onPressed: () {
                                setState(() {
                                  _actionControllers.removeAt(index);
                                });
                              },
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "Color",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.navy,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: _colorOptions.map((color) {
                      return GestureDetector(
                        onTap: () => setState(() => _selectedColor = color),
                        child: Container(
                          margin: const EdgeInsets.only(right: 12),
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: _phaseColor(color),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: _selectedColor == color
                                  ? Colors.white
                                  : Colors.transparent,
                              width: 3,
                            ),
                            boxShadow: _selectedColor == color
                                ? [
                                    BoxShadow(
                                      color: _phaseColor(color).withOpacity(0.3),
                                      blurRadius: 8,
                                      spreadRadius: 2,
                                    )
                                  ]
                                : null,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Milestones",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.navy,
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          setState(() {
                            _milestoneControllers.add(TextEditingController());
                          });
                        },
                        icon: const Icon(Icons.add),
                        color: const Color(0xFF2D5A3D),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ReorderableListView(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    onReorder: (oldIndex, newIndex) {
                      setState(() {
                        if (newIndex > oldIndex) {
                          newIndex -= 1;
                        }
                        final item = _milestoneControllers.removeAt(oldIndex);
                        _milestoneControllers.insert(newIndex, item);
                      });
                    },
                    children: _milestoneControllers.asMap().entries.map((entry) {
                      final index = entry.key;
                      final controller = entry.value;
                      return Padding(
                        key: ValueKey(controller),
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.drag_handle,
                              color: Color(0xFF6B7A6E),
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextField(
                                controller: controller,
                                cursorColor: const Color(0xFF1B2D24),
                                decoration: InputDecoration(
                                  hintText: "Milestone ${index + 1}",
                                  hintStyle: GoogleFonts.plusJakartaSans(
                                    color: const Color(0xFF1B2D24).withOpacity(0.55),
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  filled: true,
                                  fillColor: const Color(0xFFF5F7F2),
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                ),
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 14,
                                  color: const Color(0xFF1B2D24),
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close, size: 16),
                              onPressed: () {
                                setState(() {
                                  _milestoneControllers.removeAt(index);
                                });
                              },
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: const BorderSide(color: Color(0xFFE2EAE4)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      "Cancel",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _savePhase,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2D5A3D),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      "Update Phase",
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
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _savePhase() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a phase title')),
      );
      return;
    }

    final actions = _actionControllers
        .map((controller) => controller.text.trim())
        .where((text) => text.isNotEmpty)
        .toList();

    final newFromForm = _milestoneControllers
        .map((controller) => MilestoneItem(
              id: const Uuid().v4(),
              label: controller.text.trim(),
              isCompleted: false,
              completedAt: null,
            ))
        .where((milestone) => milestone.label.isNotEmpty)
        .toList();

    final existingCompleted = widget.phase.milestones
        .where((milestone) => milestone.isCompleted)
        .toList();

    final milestones = [
      ...existingCompleted,
      ...newFromForm,
    ];

    final updatedPhase = widget.phase.copyWith(
      title: title,
      duration: _durationController.text.trim(),
      goal: _goalController.text.trim(),
      actions: actions,
      colorKey: _selectedColor,
      milestones: milestones,
    );

    // Update the phase in the roadmap
    final updatedPhases = widget.roadmap.phases.map((phase) {
      return phase.id == widget.phase.id ? updatedPhase : phase;
    }).toList();

    final updatedRoadmap = widget.roadmap.copyWith(phases: updatedPhases);
    await ref.read(roadmapListProvider.notifier).updateRoadmap(updatedRoadmap);
    ref.invalidate(roadmapListProvider);
    ref.invalidate(activeRoadmapProvider);

    if (!mounted) return;
    Navigator.of(context).pop();
  }
}
