import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/user_profile.dart';
import '../../screens/settings/settings_screen.dart';
import '../../services/hive_service.dart';
import '../../theme/app_colors.dart';

const List<Map<String, String>> _defaultRules = [
  {
  'title': 'When you want to stop',
    'colorKey': 'red',
    'body':
    'You have built real things before. A business from scratch. A team of 15. Revenue from nothing. That person is still you. 24 hours. Then come back to your anchors.',
  },
  {
  'title': 'The reset',
    'colorKey': 'blue',
    'body':
    'When you slip — and you will — take 24 hours. Then return to just your non-negotiables. Not the whole plan. Just those. They are your reset button. Always.',
  },
  {
    'title': 'The 25-minute rule',
    'colorKey': 'blue',
    'body':
    'When something new pulls at you: give it 25 minutes. Write it in Ideas. Then return. You are not killing it. You are scheduling it.',
  },
  {
  'title': 'Design your environment',
    'colorKey': 'blue',
    'body':
    'Phone away during work hours. Distractions blocked 9am–6pm. Work at your desk, not your bed. Shoes by the door the night before. Make the right thing the easy thing.',
  },
  {
  'title': 'Steady beats intense',
    'colorKey': 'blue',
    'body':
    'Intensity fades. Discipline built on willpower alone always fails. Systems win. Make the right behaviour the path of least resistance — and your instincts will follow.',
  },
];

const String _defaultManifesto =
  'I have shown up before.\nI will show up again.\nOne day at a time.\nSteady.';

Color _ruleColor(String? colorKey) {
  switch (colorKey) {
    case 'red':
      return const Color(0xFFE53935);
    case 'blue':
      return const Color(0xFF2D5A3D);
    case 'green':
      return const Color(0xFF4CAF82);
    case 'amber':
      return const Color(0xFFF4A824);
    default:
      return const Color(0xFF2D5A3D);
  }
}

class RulesScreen extends StatefulWidget {
  const RulesScreen({super.key});

  @override
  State<RulesScreen> createState() => _RulesScreenState();
}

class _RulesScreenState extends State<RulesScreen> {
  late List<Map<String, String>> _rules;
  late String _manifesto;

  @override
  void initState() {
    super.initState();
    _loadRules();
  }

  void _loadRules() {
    final profile = HiveService.getProfile();
    if (profile == null) {
      _rules = [];
      _manifesto = _defaultManifesto;
      return;
    }

    if (profile.settings.containsKey('customRules') &&
        profile.settings['customRules'] is List) {
      final rawRules = (profile.settings['customRules'] as List? ?? []);
      _rules = rawRules
          .map((e) => Map<String, String>.from(e as Map))
          .toList();
    } else {
      _rules = List.from(_defaultRules);
      _seedRules();
    }

    _manifesto =
        profile.settings['manifesto']?.toString() ?? _defaultManifesto;
  }

  Future<void> _seedRules() async {
    final profile = HiveService.getProfile();
    if (profile == null) return;

    final updated = UserProfile(
      id: profile.id,
      name: profile.name,
      nonNegotiables: profile.nonNegotiables,
      brainProtection: profile.brainProtection,
      moodLabels: profile.moodLabels,
      roadmapPhases: profile.roadmapPhases,
      settings: {
        ...profile.settings,
        'customRules':
            _rules.map((r) => Map<String, dynamic>.from(r)).toList(),
      },
      createdAt: profile.createdAt,
    );
    await HiveService.saveProfile(updated);
  }

  Future<void> _saveRules() async {
    final profile = HiveService.getProfile();
    if (profile == null) return;

    final updated = UserProfile(
      id: profile.id,
      name: profile.name,
      nonNegotiables: profile.nonNegotiables,
      brainProtection: profile.brainProtection,
      moodLabels: profile.moodLabels,
      roadmapPhases: profile.roadmapPhases,
      settings: {
        ...profile.settings,
        'customRules': _rules.map((r) => Map<String, dynamic>.from(r)).toList(),
      },
      createdAt: profile.createdAt,
    );
    await HiveService.saveProfile(updated);
  }

  Future<void> _saveManifesto(String text) async {
    final profile = HiveService.getProfile();
    if (profile == null) return;

    final updated = UserProfile(
      id: profile.id,
      name: profile.name,
      nonNegotiables: profile.nonNegotiables,
      brainProtection: profile.brainProtection,
      moodLabels: profile.moodLabels,
      roadmapPhases: profile.roadmapPhases,
      settings: {
        ...profile.settings,
        'manifesto': text,
      },
      createdAt: profile.createdAt,
    );
    await HiveService.saveProfile(updated);
    setState(() {
      _manifesto = text;
    });
  }

  @override
  Widget build(BuildContext context) {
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

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F2),
      body: Column(
        children: [
          _RulesHeader(profile: profile),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ..._rules.asMap().entries.map((entry) {
                    return Column(
                      children: [
                        _RuleCard(
                          rule: entry.value,
                          index: entry.key,
                          onEdit: () => _showEditSheet(context, entry.key),
                        ),
                        const SizedBox(height: 12),
                      ],
                    );
                  }),
                  GestureDetector(
                    onTap: () => _showAddRuleSheet(context),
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
                            "+ Add your own anchor",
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
                  _ManifestoCard(
                    text: _manifesto,
                    onEdit: () => _showEditManifesto(context),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showEditSheet(BuildContext context, int index) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      builder: (context) => _EditRuleSheet(
        rule: _rules[index],
        onSave: (updatedRule) {
          setState(() {
            _rules[index] = updatedRule;
          });
          _saveRules();
          Navigator.pop(context);
        },
      ),
    );
  }

  void _showAddRuleSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      builder: (context) => _AddRuleSheet(
        onSave: (newRule) {
          setState(() {
            _rules.add(newRule);
          });
          _saveRules();
          Navigator.pop(context);
        },
      ),
    );
  }

  void _showEditManifesto(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      builder: (context) => _EditManifestoSheet(
        text: _manifesto,
        onSave: (newText) {
          _saveManifesto(newText);
          Navigator.pop(context);
        },
      ),
    );
  }
}

class _RulesHeader extends StatelessWidget {
  final UserProfile profile;

  const _RulesHeader({required this.profile});

  @override
  Widget build(BuildContext context) {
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
                          color: Colors.white.withValues(alpha: 0.4),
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
              Text(
                "Your Anchors",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                "Read these when things get hard.",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  color: Colors.white.withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RuleCard extends StatefulWidget {
  final Map<String, String> rule;
  final int index;
  final VoidCallback onEdit;

  const _RuleCard({
    required this.rule,
    required this.index,
    required this.onEdit,
  });

  @override
  State<_RuleCard> createState() => _RuleCardState();
}

class _RuleCardState extends State<_RuleCard> {
  late bool isExpanded;

  @override
  void initState() {
    super.initState();
    isExpanded = widget.index == 0;
  }

  @override
  Widget build(BuildContext context) {
    final colorKey = widget.rule['colorKey'];
    final isRed = colorKey == 'red';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isRed
              ? const Color(0xFFE53935).withValues(alpha: 0.4)
              : const Color(0xFF2D5A3D).withValues(alpha: 0.2),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1B2D24).withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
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
              });
            },
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 4,
                    height: 44,
                    decoration: BoxDecoration(
                      color: _ruleColor(colorKey),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      widget.rule['title'] ?? '',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.navy,
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      GestureDetector(
                        onTap: widget.onEdit,
                        child: const Icon(
                          Icons.edit_outlined,
                          size: 18,
                          color: AppColors.textMuted,
                        ),
                      ),
                      const SizedBox(width: 8),
                      AnimatedRotation(
                        turns: isExpanded ? 0.5 : 0.0,
                        duration: const Duration(milliseconds: 200),
                        child: const Icon(
                          Icons.keyboard_arrow_down,
                          size: 20,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 250),
            firstChild: const SizedBox.shrink(),
            secondChild: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 1,
                    color: const Color(0xFFE8F5E0),
                    margin: const EdgeInsets.only(bottom: 16),
                  ),
                  Text(
                    widget.rule['body'] ?? '',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      color: const Color(0xFF1B2D24),
                      height: 1.7,
                    ),
                  ),
                ],
              ),
            ),
            crossFadeState:
                isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
          ),
        ],
      ),
    );
  }
}

class _EditRuleSheet extends StatefulWidget {
  final Map<String, String> rule;
  final Function(Map<String, String>) onSave;

  const _EditRuleSheet({
    required this.rule,
    required this.onSave,
  });

  @override
  State<_EditRuleSheet> createState() => _EditRuleSheetState();
}

class _EditRuleSheetState extends State<_EditRuleSheet> {
  late TextEditingController titleController;
  late TextEditingController bodyController;
  late String selectedColor;

  @override
  void initState() {
    super.initState();
    titleController = TextEditingController(text: widget.rule['title']);
    bodyController = TextEditingController(text: widget.rule['body']);
    selectedColor = widget.rule['colorKey'] ?? 'blue';
  }

  @override
  void dispose() {
    titleController.dispose();
    bodyController.dispose();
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
                "Edit Rule",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.navy,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                "TITLE",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textMuted,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: titleController,
                cursorColor: const Color(0xFF1B2D24),
                decoration: InputDecoration(
                  hintText: "Rule title",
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
              const SizedBox(height: 16),
              Text(
                "RULE TEXT",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textMuted,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: bodyController,
                maxLines: 6,
                minLines: 6,
                cursorColor: const Color(0xFF1B2D24),
                decoration: InputDecoration(
                  hintText: "Your rule",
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
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                "ACCENT COLOR",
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
                  for (final color in ['red', 'blue', 'green', 'amber'])
                    Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: _ColorOption(
                        colorKey: color,
                        color: _ruleColor(color),
                        selectedColor: selectedColor,
                        onTap: () {
                          setState(() {
                            selectedColor = color;
                          });
                        },
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.navy),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        "Cancel",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.navy,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.navy,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: () {
                        final updatedRule = {
                          'title': titleController.text.trim(),
                          'body': bodyController.text.trim(),
                          'colorKey': selectedColor,
                        };
                        widget.onSave(updatedRule);
                      },
                      child: Text(
                        "Save",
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
}

class _AddRuleSheet extends StatefulWidget {
  final Function(Map<String, String>) onSave;

  const _AddRuleSheet({required this.onSave});

  @override
  State<_AddRuleSheet> createState() => _AddRuleSheetState();
}

class _AddRuleSheetState extends State<_AddRuleSheet> {
  final titleController = TextEditingController();
  final bodyController = TextEditingController();
  String selectedColor = 'blue';

  @override
  void dispose() {
    titleController.dispose();
    bodyController.dispose();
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
                "New Rule",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.navy,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                "TITLE",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textMuted,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: titleController,
                cursorColor: const Color(0xFF1B2D24),
                decoration: InputDecoration(
                  hintText: "Rule title",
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
              const SizedBox(height: 16),
              Text(
                "RULE TEXT",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textMuted,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: bodyController,
                maxLines: 6,
                minLines: 6,
                cursorColor: const Color(0xFF1B2D24),
                decoration: InputDecoration(
                  hintText: "Your rule",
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
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                "ACCENT COLOR",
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
                  for (final color in ['red', 'blue', 'green', 'amber'])
                    Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: _ColorOption(
                        colorKey: color,
                        color: _ruleColor(color),
                        selectedColor: selectedColor,
                        onTap: () {
                          setState(() {
                            selectedColor = color;
                          });
                        },
                      ),
                    ),
                ],
              ),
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
                  onPressed: titleController.text.trim().isNotEmpty
                      ? () {
                          final newRule = {
                            'title': titleController.text.trim(),
                            'body': bodyController.text.trim(),
                            'colorKey': selectedColor,
                          };
                          widget.onSave(newRule);
                        }
                      : null,
                  child: Text(
                    "Add Rule",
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

class _ColorOption extends StatelessWidget {
  final String colorKey;
  final Color color;
  final String selectedColor;
  final VoidCallback onTap;

  const _ColorOption({
    required this.colorKey,
    required this.color,
    required this.selectedColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = selectedColor == colorKey;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: color,
          border: isSelected
              ? Border.all(color: Colors.white, width: 2)
              : null,
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: color.withValues(alpha: 0.4),
                    blurRadius: 8,
                    spreadRadius: 2,
                  ),
                ]
              : null,
        ),
        child: isSelected
            ? const Icon(
                Icons.check,
                size: 16,
                color: Colors.white,
              )
            : null,
      ),
    );
  }
}

class _ManifestoCard extends StatelessWidget {
  final String text;
  final VoidCallback onEdit;

  const _ManifestoCard({
    required this.text,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "MY MANIFESTO",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Colors.white.withValues(alpha: 0.6),
                  letterSpacing: 1.5,
                ),
              ),
              GestureDetector(
                onTap: onEdit,
                child: Icon(
                  Icons.edit_outlined,
                  size: 16,
                  color: Colors.white.withValues(alpha: 0.5),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            text,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 16,
              color: Colors.white,
              height: 1.8,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}

class _EditManifestoSheet extends StatefulWidget {
  final String text;
  final Function(String) onSave;

  const _EditManifestoSheet({
    required this.text,
    required this.onSave,
  });

  @override
  State<_EditManifestoSheet> createState() => _EditManifestoSheetState();
}

class _EditManifestoSheetState extends State<_EditManifestoSheet> {
  late TextEditingController controller;

  @override
  void initState() {
    super.initState();
    controller = TextEditingController(text: widget.text);
  }

  @override
  void dispose() {
    controller.dispose();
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
              const SizedBox(height: 16),
              Text(
                "My Manifesto",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.navy,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "Your personal statement. Read it when things get hard.",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: controller,
                maxLines: 8,
                minLines: 8,
                cursorColor: const Color(0xFF1B2D24),
                decoration: InputDecoration(
                  hintText: "Your manifesto",
                  hintStyle: GoogleFonts.plusJakartaSans(
                    color: const Color(0xFF1B2D24).withOpacity(0.55),
                  ),
                  filled: true,
                  fillColor: const Color(0xFFF5F7F2),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: AppColors.navy,
                      width: 1.5,
                    ),
                  ),
                  contentPadding: const EdgeInsets.all(14),
                ),
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 15,
                  color: const Color(0xFF1B2D24),
                  height: 1.6,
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
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    widget.onSave(controller.text.trim());
                  },
                  child: Text(
                    "Save",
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
