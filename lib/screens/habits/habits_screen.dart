import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:uuid/uuid.dart';

import '../../models/habit_item.dart';
import '../../models/task_item.dart';
import '../../models/user_profile.dart';
import '../../providers/daily_provider.dart';
import '../../providers/task_provider.dart';
import '../../services/hive_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/app_bottom_sheet.dart';

const List<String> _emojiPickerOptions = [
  '😴','🏃','🏢','📖','🧘',
  '💪','🥗','💧','✍️','🎯',
  '🚶','🧹','📵','🌅','🏋️',
  '🎨','💼','🤝','🧠','❤️',
  '⭐','🔥','💡','🎵','🏊',
  '🚴','📝','🌿','☕','🎮',
];

Future<void> _showEmojiPickerSheet({
  required BuildContext context,
  required ValueChanged<String> onSelected,
}) async {
  await AppBottomSheet.show<void>(
    context,
    Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: const Color(0xFFE2EAE4),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            "Pick an emoji",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1B2D24),
            ),
          ),
          const SizedBox(height: 16),
          GridView.count(
            shrinkWrap: true,
            crossAxisCount: 6,
            children: _emojiPickerOptions
                .map(
                  (emoji) => GestureDetector(
                    onTap: () {
                      onSelected(emoji);
                      Navigator.pop(context);
                    },
                    child: Container(
                      margin: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5F7F2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text(
                          emoji,
                          style: const TextStyle(fontSize: 22),
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    ),
  );
}

class HabitsScreen extends StatefulWidget {
  final int initialTab;

  const HabitsScreen({super.key, this.initialTab = 0});

  @override
  State<HabitsScreen> createState() => _HabitsScreenState();
}

class _HabitsScreenState extends State<HabitsScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 3,
      vsync: this,
      initialIndex: widget.initialTab,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F2),
      body: Column(
        children: [
          _HabitsHeader(tabController: _tabController),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: const [
                _HabitListTab(category: 'nonNeg'),
                _HabitListTab(category: 'brainProtect'),
                _TaskListTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HabitsHeader extends StatelessWidget {
  final TabController tabController;

  const _HabitsHeader({required this.tabController});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF1B2D24),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: const Icon(
                      Icons.arrow_back,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  Text(
                    "Habits & Tasks",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 24), // Balance row
                ],
              ),
              const SizedBox(height: 16),
              Text(
                "Manage your daily habits and tasks.",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  color: Colors.white.withOpacity(0.6),
                ),
              ),
              const SizedBox(height: 16),
              TabBar(
                controller: tabController,
                indicatorColor: Colors.white,
                indicatorWeight: 2,
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white.withOpacity(0.5),
                labelStyle: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
                tabs: const [
                  Tab(text: "Non-Negotiables"),
                  Tab(text: "Brain Protection"),
                  Tab(text: "Tasks"),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HabitListTab extends ConsumerStatefulWidget {
  final String category;

  const _HabitListTab({required this.category});

  @override
  ConsumerState<_HabitListTab> createState() => _HabitListTabState();
}

class _HabitListTabState extends ConsumerState<_HabitListTab> {
  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider);
    if (profile == null) return const SizedBox.shrink();

    final habits = widget.category == 'nonNeg'
        ? profile.nonNegotiables
        : profile.brainProtection;

    if (habits.isEmpty) {
      return _EmptyHabitState(
        message: widget.category == 'nonNeg'
            ? "Add your daily non-negotiables"
            : "Add brain protection habits",
        subtext: widget.category == 'nonNeg'
            ? "These are the habits that make a day a success."
            : "Habits that protect your focus and mental energy.",
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F2),
      body: ReorderableListView(
        onReorder: (oldIndex, newIndex) => _reorderHabits(oldIndex, newIndex),
        children: habits.map((habit) => _HabitEditRow(
          key: ValueKey(habit.id),
          habit: habit,
          category: widget.category,
        )).toList(),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddHabitSheet(context),
        backgroundColor: AppColors.navy,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  void _reorderHabits(int oldIndex, int newIndex) {
    final profile = ref.read(profileProvider);
    if (profile == null) return;

    final habits = widget.category == 'nonNeg'
        ? [...profile.nonNegotiables]
        : [...profile.brainProtection];

    if (oldIndex < newIndex) {
      newIndex -= 1;
    }

    final habit = habits.removeAt(oldIndex);
    habits.insert(newIndex, habit);

    // Update sortOrder
    for (int i = 0; i < habits.length; i++) {
      habits[i] = HabitItem(
        id: habits[i].id,
        label: habits[i].label,
        emoji: habits[i].emoji,
        category: habits[i].category,
        isActive: habits[i].isActive,
        sortOrder: i,
      );
    }

    final updatedProfile = UserProfile(
      id: profile.id,
      name: profile.name,
      nonNegotiables: widget.category == 'nonNeg' ? habits : profile.nonNegotiables,
      brainProtection: widget.category == 'brainProtect' ? habits : profile.brainProtection,
      moodLabels: profile.moodLabels,
      roadmapPhases: profile.roadmapPhases,
      settings: profile.settings,
      dailyTaskTemplates: profile.dailyTaskTemplates,
      createdAt: profile.createdAt,
    );

    HiveService.saveProfile(updatedProfile);
    ref.invalidate(profileProvider);
    setState(() {});
  }

  void _showAddHabitSheet(BuildContext context) {
    AppBottomSheet.show<void>(
      context,
      _AddHabitSheet(category: widget.category),
    );
  }
}

class _TaskListTab extends ConsumerStatefulWidget {
  const _TaskListTab();

  @override
  ConsumerState<_TaskListTab> createState() => _TaskListTabState();
}

class _TaskListTabState extends ConsumerState<_TaskListTab> {
  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider);
    if (profile == null) return const SizedBox.shrink();

    final templates = profile.dailyTaskTemplates;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F2),
      body: templates.isEmpty
          ? const _EmptyHabitState(
              message: "Add recurring tasks",
              subtext: "Tasks that repeat daily to build consistency.",
            )
          : ReorderableListView(
              onReorder: (oldIndex, newIndex) => _reorderTasks(oldIndex, newIndex),
              children: templates.map((task) => _TaskEditRow(
                key: ValueKey(task.id),
                task: task,
              )).toList(),
            ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF1B2D24),
        icon: const Icon(Icons.add, color: Colors.white, size: 20),
        label: const Text(
          "Add Task",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        onPressed: () => _showAddTaskSheet(context, ref),
      ),
    );
  }

  void _reorderTasks(int oldIndex, int newIndex) {
    final profile = ref.read(profileProvider);
    if (profile == null) return;

    final tasks = [...profile.dailyTaskTemplates];

    if (oldIndex < newIndex) {
      newIndex -= 1;
    }

    final task = tasks.removeAt(oldIndex);
    tasks.insert(newIndex, task);

    // Update sortOrder
    for (int i = 0; i < tasks.length; i++) {
      tasks[i] = TaskItem(
        id: tasks[i].id,
        label: tasks[i].label,
        emoji: tasks[i].emoji,
        isCompleted: tasks[i].isCompleted,
        dateKey: tasks[i].dateKey,
        sortOrder: i,
        createdAt: tasks[i].createdAt,
      );
    }

    final updatedProfile = UserProfile(
      id: profile.id,
      name: profile.name,
      nonNegotiables: profile.nonNegotiables,
      brainProtection: profile.brainProtection,
      moodLabels: profile.moodLabels,
      roadmapPhases: profile.roadmapPhases,
      settings: profile.settings,
      dailyTaskTemplates: tasks,
      createdAt: profile.createdAt,
    );

    HiveService.saveProfile(updatedProfile);
    ref.invalidate(profileProvider);
    setState(() {});
  }

  void _showAddTaskSheet(BuildContext context, WidgetRef ref) {
    AppBottomSheet.show<void>(
      context,
      const _AddTaskSheet(),
    );
  }
}

class _EmptyHabitState extends StatelessWidget {
  final String message;
  final String subtext;

  const _EmptyHabitState({
    required this.message,
    required this.subtext,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.lightbulb_outline,
              size: 48,
              color: AppColors.textMuted.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            Text(
              message,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.navy,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              subtext,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                color: AppColors.textMuted,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _HabitEditRow extends ConsumerWidget {
  final HabitItem habit;
  final String category;

  const _HabitEditRow({
    super.key,
    required this.habit,
    required this.category,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      key: key,
      color: Colors.white,
      surfaceTintColor: Colors.transparent,
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: ListTile(
        leading: GestureDetector(
          onTap: () => _showEmojiPicker(context),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5E0),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(
                habit.emoji ?? "✨",
                style: const TextStyle(fontSize: 20),
              ),
            ),
          ),
        ),
        title: Text(
          habit.label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF1B2D24),
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit_outlined, size: 20),
              color: AppColors.textMuted,
              onPressed: () => _showEditHabitSheet(context),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, size: 20),
              color: const Color(0xFFE53935),
              onPressed: () => _showDeleteDialog(context, ref),
            ),
            const Icon(Icons.drag_handle, size: 20, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }

  void _showEmojiPicker(BuildContext context) {
    _showEditHabitSheet(context);
  }

  void _showEditHabitSheet(BuildContext context) {
    AppBottomSheet.show<void>(
      context,
      _EditHabitSheet(habit: habit, category: category),
    );
  }

  void _showDeleteDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Habit'),
        content: Text('Are you sure you want to delete "${habit.label}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              _deleteHabit(ref);
              Navigator.of(context).pop();
            },
            child: const Text('Delete', style: TextStyle(color: Color(0xFFE53935))),
          ),
        ],
      ),
    );
  }

  void _deleteHabit(WidgetRef ref) {
    final profile = ref.read(profileProvider);
    if (profile == null) return;

    final updatedHabits = category == 'nonNeg'
        ? profile.nonNegotiables.where((h) => h.id != habit.id).toList()
        : profile.brainProtection.where((h) => h.id != habit.id).toList();

    final updatedProfile = UserProfile(
      id: profile.id,
      name: profile.name,
      nonNegotiables: category == 'nonNeg' ? updatedHabits : profile.nonNegotiables,
      brainProtection: category == 'brainProtect' ? updatedHabits : profile.brainProtection,
      moodLabels: profile.moodLabels,
      roadmapPhases: profile.roadmapPhases,
      settings: profile.settings,
      dailyTaskTemplates: profile.dailyTaskTemplates,
      createdAt: profile.createdAt,
    );

    HiveService.saveProfile(updatedProfile);
    ref.invalidate(profileProvider);
  }
}

class _TaskEditRow extends ConsumerWidget {
  final TaskItem task;

  const _TaskEditRow({
    super.key,
    required this.task,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      key: key,
      color: Colors.white,
      surfaceTintColor: Colors.transparent,
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: ListTile(
        leading: GestureDetector(
          onTap: () => _showEmojiPicker(context),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5E0),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(
                task.emoji ?? "✅",
                style: const TextStyle(fontSize: 20),
              ),
            ),
          ),
        ),
        title: Text(
          task.label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF1B2D24),
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit_outlined, size: 20),
              color: AppColors.textMuted,
              onPressed: () => _showEditTaskSheet(context),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, size: 20),
              color: const Color(0xFFE53935),
              onPressed: () => _showDeleteDialog(context, ref),
            ),
            const Icon(Icons.drag_handle, size: 20, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }

  void _showEmojiPicker(BuildContext context) {
    _showEditTaskSheet(context);
  }

  void _showEditTaskSheet(BuildContext context) {
    AppBottomSheet.show<void>(
      context,
      _EditTaskSheet(task: task),
    );
  }

  void _showDeleteDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Task'),
        content: Text('Are you sure you want to delete "${task.label}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              _deleteTask(ref);
              Navigator.of(context).pop();
            },
            child: const Text('Delete', style: TextStyle(color: Color(0xFFE53935))),
          ),
        ],
      ),
    );
  }

  void _deleteTask(WidgetRef ref) {
    final profile = ref.read(profileProvider);
    if (profile == null) return;

    final updatedTasks = profile.dailyTaskTemplates.where((t) => t.id != task.id).toList();

    final updatedProfile = UserProfile(
      id: profile.id,
      name: profile.name,
      nonNegotiables: profile.nonNegotiables,
      brainProtection: profile.brainProtection,
      moodLabels: profile.moodLabels,
      roadmapPhases: profile.roadmapPhases,
      settings: profile.settings,
      dailyTaskTemplates: updatedTasks,
      createdAt: profile.createdAt,
    );

    HiveService.saveProfile(updatedProfile);
    ref.invalidate(profileProvider);
  }
}

class _AddHabitSheet extends ConsumerStatefulWidget {
  final String category;

  const _AddHabitSheet({required this.category});

  @override
  ConsumerState<_AddHabitSheet> createState() => _AddHabitSheetState();
}

class _AddHabitSheetState extends ConsumerState<_AddHabitSheet> {
  final _labelController = TextEditingController();
  String _selectedEmoji = "✨";

  @override
  void dispose() {
    _labelController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Container(
          color: Colors.white,
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              Text(
                "Add Habit",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1B2D24),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  GestureDetector(
                    onTap: () => _showEmojiPicker(),
                    child: Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5F7F2),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFFE2EAE4),
                          width: 1,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          _selectedEmoji,
                          style: const TextStyle(fontSize: 24),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _labelController,
                      autofocus: true,
                      cursorColor: const Color(0xFF1B2D24),
                      decoration: InputDecoration(
                        hintText: "Habit name...",
                        hintStyle: GoogleFonts.plusJakartaSans(
                          color: const Color(0xFF6B7A6E),
                        ),
                        filled: true,
                        fillColor: const Color(0xFFF5F7F2),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Color(0xFF1B2D24), width: 1),
                        ),
                      ),
                      style: GoogleFonts.plusJakartaSans(
                        color: const Color(0xFF1B2D24),
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1B2D24),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: _addHabit,
                  child: Text(
                    "Add Habit",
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

  void _showEmojiPicker() {
    _showEmojiPickerSheet(
      context: context,
      onSelected: (emoji) {
        setState(() => _selectedEmoji = emoji);
      },
    );
  }

  void _addHabit() {
    final profile = ref.read(profileProvider);
    if (profile == null) return;
    if (_labelController.text.trim().isEmpty) return;

    final newHabit = HabitItem(
      id: const Uuid().v4(),
      label: _labelController.text.trim(),
      emoji: _selectedEmoji,
      category: widget.category,
      isActive: true,
      sortOrder: widget.category == 'nonNeg'
          ? profile.nonNegotiables.length
          : profile.brainProtection.length,
    );

    final updatedHabits = widget.category == 'nonNeg'
        ? [...profile.nonNegotiables, newHabit]
        : [...profile.brainProtection, newHabit];

    final updatedProfile = UserProfile(
      id: profile.id,
      name: profile.name,
      nonNegotiables: widget.category == 'nonNeg' ? updatedHabits : profile.nonNegotiables,
      brainProtection: widget.category == 'brainProtect' ? updatedHabits : profile.brainProtection,
      moodLabels: profile.moodLabels,
      roadmapPhases: profile.roadmapPhases,
      settings: profile.settings,
      dailyTaskTemplates: profile.dailyTaskTemplates,
      createdAt: profile.createdAt,
    );

    HiveService.saveProfile(updatedProfile);
    ref.invalidate(profileProvider);
    Navigator.of(context).pop();
  }
}

class _AddTaskSheet extends ConsumerStatefulWidget {
  const _AddTaskSheet();

  @override
  ConsumerState<_AddTaskSheet> createState() => _AddTaskSheetState();
}

class _AddTaskSheetState extends ConsumerState<_AddTaskSheet> {
  final _labelController = TextEditingController();
  String _selectedEmoji = "✅";

  @override
  void dispose() {
    _labelController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Text(
              "Add Recurring Task",
              style: GoogleFonts.plusJakartaSans(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.navy,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                GestureDetector(
                  onTap: () => _showEmojiPicker(),
                  child: Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F5E0),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xFFE2EAE4),
                        width: 1,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        _selectedEmoji,
                        style: const TextStyle(fontSize: 24),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _labelController,
                    autofocus: true,
                    cursorColor: const Color(0xFF1B2D24),
                    decoration: InputDecoration(
                      hintText: "Task name...",
                      hintStyle: GoogleFonts.plusJakartaSans(
                        color: const Color(0xFF1B2D24).withOpacity(0.55),
                      ),
                      filled: true,
                      fillColor: const Color(0xFFF5F7F2),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    style: GoogleFonts.plusJakartaSans(
                      color: const Color(0xFF1B2D24),
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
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
                onPressed: _addTask,
                child: Text(
                  "Add Task",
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
    );
  }

  void _showEmojiPicker() {
    _showEmojiPickerSheet(
      context: context,
      onSelected: (emoji) {
        setState(() => _selectedEmoji = emoji);
      },
    );
  }

  void _addTask() {
    final profile = ref.read(profileProvider);
    if (profile == null) return;
    if (_labelController.text.trim().isEmpty) return;

    final today = DateTime.now();
    final dateKey = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

    // Add to templates
    final templateTask = TaskItem(
      id: const Uuid().v4(),
      label: _labelController.text.trim(),
      emoji: _selectedEmoji,
      isCompleted: false,
      dateKey: 'template', // Special key for templates
      sortOrder: profile.dailyTaskTemplates.length,
      createdAt: DateTime.now(),
    );

    // Add today's instance
    final todayTask = TaskItem(
      id: const Uuid().v4(),
      label: _labelController.text.trim(),
      emoji: _selectedEmoji,
      isCompleted: false,
      dateKey: dateKey,
      sortOrder: profile.dailyTaskTemplates.length,
      createdAt: DateTime.now(),
    );

    final updatedTemplates = [...profile.dailyTaskTemplates, templateTask];

    final updatedProfile = UserProfile(
      id: profile.id,
      name: profile.name,
      nonNegotiables: profile.nonNegotiables,
      brainProtection: profile.brainProtection,
      moodLabels: profile.moodLabels,
      roadmapPhases: profile.roadmapPhases,
      settings: profile.settings,
      dailyTaskTemplates: updatedTemplates,
      createdAt: profile.createdAt,
    );

    HiveService.saveProfile(updatedProfile);
    ref.read(taskListProvider.notifier).addTask(todayTask);
    ref.invalidate(taskProvider);
    ref.invalidate(profileProvider);
    Navigator.of(context).pop();
  }
}

class _EditHabitSheet extends ConsumerStatefulWidget {
  final HabitItem habit;
  final String category;

  const _EditHabitSheet({required this.habit, required this.category});

  @override
  ConsumerState<_EditHabitSheet> createState() => _EditHabitSheetState();
}

class _EditHabitSheetState extends ConsumerState<_EditHabitSheet> {
  late final TextEditingController _labelController;
  late String _selectedEmoji;

  @override
  void initState() {
    super.initState();
    _labelController = TextEditingController(text: widget.habit.label);
    _selectedEmoji = widget.habit.emoji ?? "✨";
  }

  @override
  void dispose() {
    _labelController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Text(
              "Edit Habit",
              style: GoogleFonts.plusJakartaSans(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.navy,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                GestureDetector(
                  onTap: () => _showEmojiPicker(),
                  child: Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F5E0),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xFFE2EAE4),
                        width: 1,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        _selectedEmoji,
                        style: const TextStyle(fontSize: 24),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _labelController,
                    autofocus: true,
                    cursorColor: const Color(0xFF1B2D24),
                    decoration: InputDecoration(
                      hintText: "Habit name...",
                      hintStyle: GoogleFonts.plusJakartaSans(
                        color: const Color(0xFF1B2D24).withOpacity(0.55),
                      ),
                      filled: true,
                      fillColor: const Color(0xFFF5F7F2),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    style: GoogleFonts.plusJakartaSans(
                      color: const Color(0xFF1B2D24),
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(
                      "Cancel",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.navy,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: _labelController.text.trim().isNotEmpty
                        ? () => _updateHabit()
                        : null,
                    child: Text(
                      "Update",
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

  void _showEmojiPicker() {
    _showEmojiPickerSheet(
      context: context,
      onSelected: (emoji) {
        setState(() => _selectedEmoji = emoji);
      },
    );
  }

  void _updateHabit() {
    final profile = ref.read(profileProvider);
    if (profile == null) return;

    final updatedHabit = HabitItem(
      id: widget.habit.id,
      label: _labelController.text.trim(),
      emoji: _selectedEmoji,
      category: widget.habit.category,
      isActive: widget.habit.isActive,
      sortOrder: widget.habit.sortOrder,
    );

    final updatedHabits = widget.category == 'nonNeg'
        ? profile.nonNegotiables.map((h) => h.id == widget.habit.id ? updatedHabit : h).toList()
        : profile.brainProtection.map((h) => h.id == widget.habit.id ? updatedHabit : h).toList();

    final updatedProfile = UserProfile(
      id: profile.id,
      name: profile.name,
      nonNegotiables: widget.category == 'nonNeg' ? updatedHabits : profile.nonNegotiables,
      brainProtection: widget.category == 'brainProtect' ? updatedHabits : profile.brainProtection,
      moodLabels: profile.moodLabels,
      roadmapPhases: profile.roadmapPhases,
      settings: profile.settings,
      dailyTaskTemplates: profile.dailyTaskTemplates,
      createdAt: profile.createdAt,
    );

    HiveService.saveProfile(updatedProfile);
    ref.invalidate(profileProvider);
    Navigator.of(context).pop();
  }
}

class _EditTaskSheet extends ConsumerStatefulWidget {
  final TaskItem task;

  const _EditTaskSheet({required this.task});

  @override
  ConsumerState<_EditTaskSheet> createState() => _EditTaskSheetState();
}

class _EditTaskSheetState extends ConsumerState<_EditTaskSheet> {
  late final TextEditingController _labelController;
  late String _selectedEmoji;

  @override
  void initState() {
    super.initState();
    _labelController = TextEditingController(text: widget.task.label);
    _selectedEmoji = widget.task.emoji ?? "✅";
  }

  @override
  void dispose() {
    _labelController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Text(
              "Edit Task",
              style: GoogleFonts.plusJakartaSans(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.navy,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                GestureDetector(
                  onTap: () => _showEmojiPicker(),
                  child: Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F5E0),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xFFE2EAE4),
                        width: 1,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        _selectedEmoji,
                        style: const TextStyle(fontSize: 24),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _labelController,
                    autofocus: true,
                    cursorColor: const Color(0xFF1B2D24),
                    decoration: InputDecoration(
                      hintText: "Task name...",
                      hintStyle: GoogleFonts.plusJakartaSans(
                        color: const Color(0xFF1B2D24).withOpacity(0.55),
                      ),
                      filled: true,
                      fillColor: const Color(0xFFF5F7F2),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    style: GoogleFonts.plusJakartaSans(
                      color: const Color(0xFF1B2D24),
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(
                      "Cancel",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.navy,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: _labelController.text.trim().isNotEmpty
                        ? () => _updateTask()
                        : null,
                    child: Text(
                      "Update",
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

  void _showEmojiPicker() {
    _showEmojiPickerSheet(
      context: context,
      onSelected: (emoji) {
        setState(() => _selectedEmoji = emoji);
      },
    );
  }

  void _updateTask() {
    final profile = ref.read(profileProvider);
    if (profile == null) return;

    final updatedTask = TaskItem(
      id: widget.task.id,
      label: _labelController.text.trim(),
      emoji: _selectedEmoji,
      isCompleted: widget.task.isCompleted,
      dateKey: widget.task.dateKey,
      sortOrder: widget.task.sortOrder,
      createdAt: widget.task.createdAt,
    );

    final updatedTasks = profile.dailyTaskTemplates.map((t) => t.id == widget.task.id ? updatedTask : t).toList();

    final updatedProfile = UserProfile(
      id: profile.id,
      name: profile.name,
      nonNegotiables: profile.nonNegotiables,
      brainProtection: profile.brainProtection,
      moodLabels: profile.moodLabels,
      roadmapPhases: profile.roadmapPhases,
      settings: profile.settings,
      dailyTaskTemplates: updatedTasks,
      createdAt: profile.createdAt,
    );

    HiveService.saveProfile(updatedProfile);
    ref.invalidate(profileProvider);
    Navigator.of(context).pop();
  }
}