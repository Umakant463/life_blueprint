import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../models/roadmap_model.dart';
import '../../providers/navigation_provider.dart';
import '../../providers/roadmap_provider.dart';
import '../../screens/settings/settings_screen.dart';
import '../../services/hive_service.dart';
import '../../theme/app_colors.dart';
import 'roadmap_detail_screen.dart';

class RoadmapScreen extends ConsumerWidget {
  const RoadmapScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roadmaps = ref.watch(roadmapListProvider);
    final totalMilestones = roadmaps.expand((r) => r.phases).expand((p) => p.milestones).length;
    final completedMilestones = roadmaps.expand((r) => r.phases).expand((p) => p.milestones.where((m) => m.isCompleted)).length;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F2),
      body: Column(
        children: [
          _RoadmapListHeader(
            roadmaps: roadmaps,
            totalMilestones: totalMilestones,
            completedMilestones: completedMilestones,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 100),
              child: roadmaps.isEmpty
                  ? _EmptyRoadmapState()
                  : Column(
                      children: roadmaps.map((roadmap) => _RoadmapCard(roadmap: roadmap)).toList(),
                    ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.navy,
        icon: const Icon(Icons.add, color: Colors.white),
        label: Text(
          'Create Roadmap',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        onPressed: () => _showCreateRoadmapSheet(context),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}

class _RoadmapListHeader extends ConsumerWidget {
  final List<RoadmapModel> roadmaps;
  final int totalMilestones;
  final int completedMilestones;

  const _RoadmapListHeader({
    required this.roadmaps,
    required this.totalMilestones,
    required this.completedMilestones,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = HiveService.getProfile();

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
                "Where you are going and\nhow you will get there.",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  color: Colors.white.withOpacity(0.6),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  _StatPill(
                    value: "${roadmaps.length}",
                    label: "roadmaps",
                  ),
                  const SizedBox(width: 10),
                  _StatPill(
                    value: "$totalMilestones",
                    label: "milestones",
                  ),
                  const SizedBox(width: 10),
                  _StatPill(
                    value: "$completedMilestones",
                    label: "completed",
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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withOpacity(0.15),
          width: 1,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          Text(
            label,
            style: GoogleFonts.dmSans(
              fontSize: 11,
              color: Colors.white.withOpacity(0.6),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyRoadmapState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: const Color(0xFFE8F5E0),
                borderRadius: BorderRadius.circular(32),
              ),
              child: const Icon(
                Icons.map_outlined,
                size: 32,
                color: Color(0xFF2D5A3D),
              ),
            ),
            const SizedBox(height: 16),
          Text(
            "No roadmaps yet",
            style: GoogleFonts.plusJakartaSans(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.navy,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Create your first roadmap to start planning your journey.",
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              color: AppColors.textMuted,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () => _showCreateRoadmapSheet(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.navy,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              "Create Roadmap",
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
      ),
    );
  }
}

class _RoadmapCard extends ConsumerWidget {
  final RoadmapModel roadmap;

  const _RoadmapCard({required this.roadmap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final totalMilestones = roadmap.phases.expand((p) => p.milestones).length;
    final completedMilestones = roadmap.phases.expand((p) => p.milestones.where((m) => m.isCompleted)).length;
    final progress = totalMilestones == 0 ? 0.0 : completedMilestones / totalMilestones;

    return Column(
      children: [
        GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => RoadmapDetailScreen(roadmap: roadmap),
              ),
            );
          },
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: roadmap.isActive
                    ? const Color(0xFF2D5A3D).withOpacity(0.4)
                    : const Color(0xFFE2EAE4),
                width: roadmap.isActive ? 2 : 1,
              ),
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (roadmap.isActive)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              margin: const EdgeInsets.only(bottom: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE8F5E0),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                "ACTIVE",
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF2D5A3D),
                                  letterSpacing: 1,
                                ),
                              ),
                            ),
                          Text(
                            roadmap.title,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: AppColors.navy,
                            ),
                          ),
                          if (roadmap.description?.isNotEmpty ?? false)
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Text(
                                roadmap.description!,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    PopupMenuButton<String>(
                      icon: Icon(
                        Icons.more_vert,
                        size: 20,
                        color: AppColors.textMuted,
                      ),
                      onSelected: (value) {
                        switch (value) {
                          case 'set_active':
                            ref.read(roadmapListProvider.notifier).setActive(roadmap.id);
                            break;
                          case 'edit':
                            _showEditRoadmapSheet(context, roadmap);
                            break;
                          case 'delete':
                            _showDeleteDialog(context, ref, roadmap);
                            break;
                        }
                      },
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: 'set_active',
                          child: Row(
                            children: [
                              Icon(Icons.check_circle_outline, size: 18),
                              SizedBox(width: 8),
                              Text('Set as active'),
                            ],
                          ),
                        ),
                        const PopupMenuItem(
                          value: 'edit',
                          child: Row(
                            children: [
                              Icon(Icons.edit_outlined, size: 18),
                              SizedBox(width: 8),
                              Text('Edit'),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: 'delete',
                          child: Row(
                            children: [
                              Icon(Icons.delete_outline, size: 18, color: const Color(0xFFE53935)),
                              SizedBox(width: 8),
                              Text('Delete', style: TextStyle(color: const Color(0xFFE53935))),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "${roadmap.phases.length} phases",
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  color: AppColors.textMuted,
                                ),
                              ),
                              Text(
                                "$completedMilestones/$totalMilestones milestones",
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 6,
                              backgroundColor: const Color(0xFFE8F5E0),
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                Color(0xFF2D5A3D),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (roadmap.phases.isNotEmpty)
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: roadmap.phases.map((phase) {
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          margin: const EdgeInsets.only(right: 6),
                          decoration: BoxDecoration(
                            color: _phaseColor(phase.colorKey).withOpacity(0.12),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: _phaseColor(phase.colorKey).withOpacity(0.3),
                              width: 1,
                            ),
                          ),
                          child: Text(
                            phase.title,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: _phaseColor(phase.colorKey),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Created ${DateFormat('MMM d, yyyy').format(roadmap.createdAt)}",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        color: AppColors.textMuted,
                      ),
                    ),
                    Row(
                      children: [
                        Text(
                          "View details",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF2D5A3D),
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.chevron_right,
                          size: 14,
                          color: Color(0xFF2D5A3D),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}

void _showCreateRoadmapSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    builder: (context) => const _CreateEditRoadmapSheet(),
  );
}

void _showEditRoadmapSheet(BuildContext context, RoadmapModel roadmap) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    builder: (context) => _CreateEditRoadmapSheet(roadmap: roadmap),
  );
}

void _showDeleteDialog(BuildContext context, WidgetRef ref, RoadmapModel roadmap) {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Delete Roadmap'),
      content: Text('Are you sure you want to delete "${roadmap.title}"? This action cannot be undone.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () {
            ref.read(roadmapListProvider.notifier).deleteRoadmap(roadmap.id);
            Navigator.of(context).pop();
          },
          child: const Text('Delete', style: TextStyle(color: Color(0xFFE53935))),
        ),
      ],
    ),
  );
}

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

class _CreateEditRoadmapSheet extends ConsumerStatefulWidget {
  final RoadmapModel? roadmap;

  const _CreateEditRoadmapSheet({this.roadmap});

  @override
  _CreateEditRoadmapSheetState createState() => _CreateEditRoadmapSheetState();
}

class _CreateEditRoadmapSheetState extends ConsumerState<_CreateEditRoadmapSheet> {
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late bool _isActive;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.roadmap?.title ?? '');
    _descriptionController = TextEditingController(text: widget.roadmap?.description ?? '');
    _isActive = widget.roadmap?.isActive ?? false;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.roadmap != null;

    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  isEditing ? "Edit Roadmap" : "Create Roadmap",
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
            TextField(
              controller: _titleController,
              cursorColor: const Color(0xFF1B2D24),
              decoration: InputDecoration(
                labelText: "Title",
                hintText: "Enter roadmap title",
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
              controller: _descriptionController,
              maxLines: 3,
              cursorColor: const Color(0xFF1B2D24),
              decoration: InputDecoration(
                labelText: "Description (optional)",
                hintText: "Describe your roadmap goals",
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
              children: [
                Checkbox(
                  value: _isActive,
                  onChanged: (value) {
                    setState(() {
                      _isActive = value ?? false;
                    });
                  },
                  activeColor: const Color(0xFF2D5A3D),
                ),
                Text(
                  "Set as active roadmap",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    color: AppColors.navy,
                  ),
                ),
              ],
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
                    onPressed: _saveRoadmap,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2D5A3D),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      isEditing ? "Update" : "Create",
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
    );
  }

  void _saveRoadmap() {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a title')),
      );
      return;
    }

    if (widget.roadmap != null) {
      // Edit existing roadmap
      final updatedRoadmap = widget.roadmap!.copyWith(
        title: title,
        description: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
        isActive: _isActive,
      );
      ref.read(roadmapListProvider.notifier).updateRoadmap(updatedRoadmap);
    } else {
      // Create new roadmap
      final newRoadmap = RoadmapModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: title,
        description: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
        phases: [],
        createdAt: DateTime.now(),
        isActive: _isActive,
      );
      ref.read(roadmapListProvider.notifier).addRoadmap(newRoadmap);
    }

    Navigator.of(context).pop();
  }
}