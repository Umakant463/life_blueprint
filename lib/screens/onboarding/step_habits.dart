import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../theme/app_colors.dart';
import '../../widgets/grid_background.dart';
import 'onboarding_state.dart';

class StepHabits extends ConsumerStatefulWidget {
  final VoidCallback onStart;

  const StepHabits({super.key, required this.onStart});

  @override
  ConsumerState<StepHabits> createState() => _StepHabitsState();
}

class _StepHabitsState extends ConsumerState<StepHabits> {
  final _listKey = GlobalKey<AnimatedListState>();
  final Map<String, TextEditingController> _controllers = {};
  final Map<String, FocusNode> _focusNodes = {};
  late List<OnboardingHabitDraft> _habits;

  final _brainListKey = GlobalKey<AnimatedListState>();
  final Map<String, TextEditingController> _brainControllers = {};
  final Map<String, FocusNode> _brainFocusNodes = {};
  late List<OnboardingHabitDraft> _brainHabits;

  static const _emojiOptions = [
    '😴',
    '🏃',
    '🏢',
    '📖',
    '🧘',
    '💪',
    '🥗',
    '💧',
    '✍️',
    '🎯',
    '🚶',
    '🧹',
    '📵',
    '🌅',
    '🏋️',
    '🎨',
    '💼',
    '🤝',
    '🧠',
    '❤️',
  ];

  @override
  void initState() {
    super.initState();
    _habits = [...ref.read(onboardingHabitsProvider)];
    for (final item in _habits) {
      _controllers[item.id] = TextEditingController(text: item.label);
      _focusNodes[item.id] = FocusNode();
    }

    _brainHabits = [...ref.read(onboardingBrainProtectionProvider)];
    for (final item in _brainHabits) {
      _brainControllers[item.id] = TextEditingController(text: item.label);
      _brainFocusNodes[item.id] = FocusNode();
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    for (final node in _focusNodes.values) {
      node.dispose();
    }
    for (final controller in _brainControllers.values) {
      controller.dispose();
    }
    for (final node in _brainFocusNodes.values) {
      node.dispose();
    }
    super.dispose();
  }

  void _syncProvider() {
    ref.read(onboardingHabitsProvider.notifier).state = [..._habits];
    ref.read(onboardingBrainProtectionProvider.notifier).state = [..._brainHabits];
  }

  Future<void> _pickEmoji(int index) async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        String picked = _habits[index].emoji;
        return StatefulBuilder(
          builder: (context, setModalState) => Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pick an emoji',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy,
                  ),
                ),
                const SizedBox(height: 14),
                GridView.builder(
                  shrinkWrap: true,
                  itemCount: _emojiOptions.length,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 5,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 1,
                  ),
                  itemBuilder: (_, i) {
                    final emoji = _emojiOptions[i];
                    final isSelected = picked == emoji;
                    return InkWell(
                      onTap: () => setModalState(() => picked = emoji),
                      borderRadius: BorderRadius.circular(28),
                      child: Container(
                        width: 56,
                        height: 56,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color:
                              isSelected ? AppColors.navy : AppColors.surface,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color:
                                isSelected ? AppColors.navy : AppColors.border,
                          ),
                        ),
                        child:
                            Text(emoji, style: const TextStyle(fontSize: 24)),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context, picked),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.navy,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Done'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (selected == null) return;
    setState(() {
      _habits[index] = _habits[index].copyWith(emoji: selected);
    });
    _syncProvider();
  }

  void _addHabit() {
    if (_habits.length >= 6) return;

    final id = DateTime.now().microsecondsSinceEpoch.toString();
    final newHabit = OnboardingHabitDraft(id: id, emoji: '', label: '');
    _controllers[id] = TextEditingController();
    _focusNodes[id] = FocusNode();

    final index = _habits.length;
    setState(() => _habits.add(newHabit));
    _listKey.currentState?.insertItem(
      index,
      duration: const Duration(milliseconds: 280),
    );
    _syncProvider();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNodes[id]?.requestFocus();
    });
  }

  void _removeHabit(int index) {
    if (_habits.length <= 1) return;
    final removed = _habits[index];
    final removedController = _controllers[removed.id];
    final removedFocus = _focusNodes[removed.id];

    setState(() {
      _habits.removeAt(index);
    });

    _listKey.currentState?.removeItem(
      index,
      (context, animation) => _HabitCard(
        animation: animation,
        emoji: removed.emoji,
        controller: removedController ?? TextEditingController(),
        focusNode: removedFocus ?? FocusNode(),
        canDelete: true,
        onDelete: () {},
        onEmojiTap: () {},
        onChanged: (_) {},
      ),
      duration: const Duration(milliseconds: 240),
    );

    _controllers.remove(removed.id)?.dispose();
    _focusNodes.remove(removed.id)?.dispose();
    _syncProvider();
  }

  Future<void> _pickBrainEmoji(int index) async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        String picked = _brainHabits[index].emoji;
        return StatefulBuilder(
          builder: (context, setModalState) => Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pick an emoji',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy,
                  ),
                ),
                const SizedBox(height: 14),
                GridView.builder(
                  shrinkWrap: true,
                  itemCount: _emojiOptions.length,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 5,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 1,
                  ),
                  itemBuilder: (_, i) {
                    final emoji = _emojiOptions[i];
                    final isSelected = picked == emoji;
                    return InkWell(
                      onTap: () => setModalState(() => picked = emoji),
                      borderRadius: BorderRadius.circular(28),
                      child: Container(
                        width: 56,
                        height: 56,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color:
                              isSelected ? AppColors.navy : AppColors.surface,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color:
                                isSelected ? AppColors.navy : AppColors.border,
                          ),
                        ),
                        child:
                            Text(emoji, style: const TextStyle(fontSize: 24)),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context, picked),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.navy,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Done'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (selected == null) return;
    setState(() {
      _brainHabits[index] = _brainHabits[index].copyWith(emoji: selected);
    });
    _syncProvider();
  }

  void _addBrainHabit() {
    if (_brainHabits.length >= 6) return;

    final id = 'brain_${DateTime.now().microsecondsSinceEpoch}';
    final newHabit = OnboardingHabitDraft(id: id, emoji: '', label: '');
    _brainControllers[id] = TextEditingController();
    _brainFocusNodes[id] = FocusNode();

    final index = _brainHabits.length;
    setState(() => _brainHabits.add(newHabit));
    _brainListKey.currentState?.insertItem(
      index,
      duration: const Duration(milliseconds: 280),
    );
    _syncProvider();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _brainFocusNodes[id]?.requestFocus();
    });
  }

  void _removeBrainHabit(int index) {
    final removed = _brainHabits[index];
    final removedController = _brainControllers[removed.id];
    final removedFocus = _brainFocusNodes[removed.id];

    setState(() {
      _brainHabits.removeAt(index);
    });

    _brainListKey.currentState?.removeItem(
      index,
      (context, animation) => _HabitCard(
        animation: animation,
        emoji: removed.emoji,
        controller: removedController ?? TextEditingController(),
        focusNode: removedFocus ?? FocusNode(),
        canDelete: true,
        onDelete: () {},
        onEmojiTap: () {},
        onChanged: (_) {},
      ),
      duration: const Duration(milliseconds: 240),
    );

    _brainControllers.remove(removed.id)?.dispose();
    _brainFocusNodes.remove(removed.id)?.dispose();
    _syncProvider();
  }

  @override
  Widget build(BuildContext context) {
    final canAdd = _habits.length < 6;
    final canAddBrain = _brainHabits.length < 6;
    final canStart = _habits.any((h) => h.label.trim().isNotEmpty);
    final topHeight = MediaQuery.of(context).size.height * 0.35;

    return SingleChildScrollView(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            height: topHeight,
            child: GridBackground(
              lineColor: Colors.white.withAlpha(10),
              child: DecoratedBox(
                decoration: const BoxDecoration(color: AppColors.navy),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 26, 24, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Spacer(),
                      Text(
                        'What are you willing\nto commit to?',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 32,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          height: 1.1,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Not goals. Not ambitions. Just the 2–3 things that — if you do them — make the day yours.',
                        style: GoogleFonts.dmSans(
                          fontSize: 14,
                          color: Colors.white.withAlpha(153),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AnimatedList(
                  key: _listKey,
                  initialItemCount: _habits.length,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemBuilder: (context, index, animation) {
                    final item = _habits[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _HabitCard(
                        animation: animation,
                        emoji: item.emoji,
                        controller: _controllers[item.id]!,
                        focusNode: _focusNodes[item.id]!,
                        canDelete: _habits.length > 1,
                        onDelete: () => _removeHabit(index),
                        onEmojiTap: () => _pickEmoji(index),
                        onChanged: (value) {
                          _habits[index] =
                              _habits[index].copyWith(label: value);
                          _syncProvider();
                          setState(() {});
                        },
                      ),
                    );
                  },
                ),
                if (canAdd)
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _addHabit,
                      icon: const Icon(Icons.add, size: 16),
                      label: Text(
                        '+ Add non-negotiable',
                        style: GoogleFonts.dmSans(fontWeight: FontWeight.w600),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.accent,
                        side: const BorderSide(color: AppColors.accent),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 24),
                const Divider(height: 16),
                const SizedBox(height: 8),
                Text(
                  'Brain Protection habits',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'What protects your focus? (optional)',
                  style: GoogleFonts.dmSans(
                    fontSize: 14,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 16),
                AnimatedList(
                  key: _brainListKey,
                  initialItemCount: _brainHabits.length,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemBuilder: (context, index, animation) {
                    final item = _brainHabits[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _HabitCard(
                        animation: animation,
                        emoji: item.emoji,
                        controller: _brainControllers[item.id]!,
                        focusNode: _brainFocusNodes[item.id]!,
                        canDelete: _brainHabits.isNotEmpty,
                        onDelete: () => _removeBrainHabit(index),
                        onEmojiTap: () => _pickBrainEmoji(index),
                        onChanged: (value) {
                          _brainHabits[index] =
                              _brainHabits[index].copyWith(label: value);
                          _syncProvider();
                          setState(() {});
                        },
                      ),
                    );
                  },
                ),
                if (canAddBrain)
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _addBrainHabit,
                      icon: const Icon(Icons.add, size: 16),
                      label: Text(
                        '+ Add brain protection',
                        style: GoogleFonts.dmSans(fontWeight: FontWeight.w600),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.accent,
                        side: const BorderSide(color: AppColors.accent),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: canStart ? widget.onStart : null,
                    style: ElevatedButton.styleFrom(
                      elevation: 0,
                      backgroundColor: AppColors.navy,
                      disabledBackgroundColor: AppColors.navy.withAlpha(76),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      'Let\'s go →',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HabitCard extends StatelessWidget {
  final Animation<double> animation;
  final String emoji;
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool canDelete;
  final VoidCallback onDelete;
  final VoidCallback onEmojiTap;
  final ValueChanged<String> onChanged;

  const _HabitCard({
    required this.animation,
    required this.emoji,
    required this.controller,
    required this.focusNode,
    required this.canDelete,
    required this.onDelete,
    required this.onEmojiTap,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final slide = Tween<Offset>(
      begin: const Offset(0.12, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic));

    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: slide,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0F0D2137),
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              InkWell(
                onTap: onEmojiTap,
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: AppColors.navy,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    emoji.isEmpty ? '✨' : emoji,
                    style: const TextStyle(fontSize: 21),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: controller,
                  focusNode: focusNode,
                  decoration: InputDecoration(
                    hintText: 'What makes your day a win?',
                    hintStyle: GoogleFonts.dmSans(color: AppColors.textMuted),
                    border: InputBorder.none,
                  ),
                  style: GoogleFonts.dmSans(fontSize: 15),
                  onChanged: onChanged,
                ),
              ),
              if (canDelete)
                IconButton(
                  onPressed: onDelete,
                  visualDensity: VisualDensity.compact,
                  icon: Icon(
                    Icons.close_rounded,
                    color: AppColors.red.withAlpha(220),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
