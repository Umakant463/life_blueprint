import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../models/budget_settings.dart';
import '../../models/user_profile.dart';
import '../../providers/daily_provider.dart';
import '../../screens/habits/habits_screen.dart';
import '../../screens/onboarding/onboarding_screen.dart';
import '../../services/export_service.dart';
import '../../services/hive_service.dart';
import '../../services/notification_service.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  Future<void> _exportData() async {
    try {
      await ExportService.exportData();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data exported successfully')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Export failed: $e')),
      );
    }
  }

  Future<void> _importData() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
        withData: true,
      );
      if (result == null || result.files.isEmpty) return;

      final picked = result.files.single;
      String jsonString;

      if (picked.bytes != null) {
        jsonString = String.fromCharCodes(picked.bytes!);
      } else if (picked.path != null) {
        jsonString = await File(picked.path!).readAsString();
      } else {
        throw const FormatException('Unable to read selected file');
      }

      await ExportService.importData(jsonString);
      ref.invalidate(profileProvider);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data imported successfully')),
      );
      setState(() {});
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Import failed: $e')),
      );
    }
  }

  Future<void> _saveProfile(UserProfile updated) async {
    await HiveService.saveProfile(updated);
    ref.invalidate(profileProvider);
    if (mounted) setState(() {});
  }

  UserProfile _copyProfile(UserProfile profile, {String? name, List<String>? moodLabels, Map<String, dynamic>? settings}) {
    return UserProfile(
      id: profile.id,
      name: name ?? profile.name,
      nonNegotiables: profile.nonNegotiables,
      brainProtection: profile.brainProtection,
      moodLabels: moodLabels ?? profile.moodLabels,
      roadmapPhases: profile.roadmapPhases,
      settings: settings ?? profile.settings,
      dailyTaskTemplates: profile.dailyTaskTemplates,
      createdAt: profile.createdAt,
    );
  }

  Future<void> _showInputSheet({
    required String title,
    required String initialValue,
    required String hint,
    required ValueChanged<String> onSave,
    TextInputType keyboardType = TextInputType.text,
  }) async {
    final controller = TextEditingController(text: initialValue);
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      builder: (context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.plusJakartaSans(
                  color: const Color(0xFF1B2D24),
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                keyboardType: keyboardType,
                style: const TextStyle(color: Color(0xFF1B2D24)),
                decoration: InputDecoration(
                  hintText: hint,
                  hintStyle: const TextStyle(color: Color(0xFF6B7A6E)),
                  filled: true,
                  fillColor: const Color(0xFFF5F7FA),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    onSave(controller.text.trim());
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1B2D24),
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 48),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Save'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _settingsTime(UserProfile profile, String key, String fallback) {
    return profile.settings[key]?.toString() ?? fallback;
  }

  String _timeLabel(BuildContext context, String hhmm) {
    if (hhmm.toUpperCase().contains('AM') || hhmm.toUpperCase().contains('PM')) {
      return hhmm;
    }

    final parts = hhmm.split(':');
    if (parts.length != 2) return hhmm;
    final hour = int.tryParse(parts[0]) ?? 0;
    final minute = int.tryParse(parts[1]) ?? 0;
    final period = hour >= 12 ? 'PM' : 'AM';
    final hour12 = hour % 12 == 0 ? 12 : hour % 12;
    return '$hour12:${minute.toString().padLeft(2, '0')} $period';
  }

  TimeOfDay _parseStoredTime(String value, TimeOfDay fallback) {
    final trimmed = value.trim();
    final regex12 = RegExp(r'^(\d{1,2}):(\d{2})\s*([AaPp][Mm])$');
    final match12 = regex12.firstMatch(trimmed);
    if (match12 != null) {
      var hour = int.parse(match12.group(1)!);
      final minute = int.parse(match12.group(2)!);
      final ampm = match12.group(3)!.toUpperCase();
      if (ampm == 'PM' && hour != 12) hour += 12;
      if (ampm == 'AM' && hour == 12) hour = 0;
      return TimeOfDay(hour: hour, minute: minute);
    }

    final regex24 = RegExp(r'^(\d{1,2}):(\d{2})$');
    final match24 = regex24.firstMatch(trimmed);
    if (match24 != null) {
      return TimeOfDay(
        hour: int.parse(match24.group(1)!),
        minute: int.parse(match24.group(2)!),
      );
    }

    return fallback;
  }

  String _formatTime12h(TimeOfDay time) {
    final period = time.hour >= 12 ? 'PM' : 'AM';
    final hour12 = time.hour % 12 == 0 ? 12 : time.hour % 12;
    return '$hour12:${time.minute.toString().padLeft(2, '0')} $period';
  }

  Future<void> _pickTime(UserProfile profile, String key, String fallback) async {
    final raw = _settingsTime(profile, key, fallback);
    final initial = _parseStoredTime(
      raw,
      key == 'morningReminder'
          ? const TimeOfDay(hour: 8, minute: 0)
          : const TimeOfDay(hour: 22, minute: 0),
    );
    final selected = await showTimePicker(
      context: context,
      initialTime: initial,
    );
    if (selected == null) return;

    final formatted = _formatTime12h(selected);

    final settings = {
      ...profile.settings,
      key: formatted,
    };
    final updated = _copyProfile(profile, settings: settings);
    await _saveProfile(updated);

    if ((updated.settings['dailyReminders'] as bool?) ?? true) {
      final morning = _settingsTime(updated, 'morningReminder', '8:00 AM');
      final evening = _settingsTime(updated, 'eveningReminder', '10:00 PM');
      await NotificationService.scheduleDailyNotifications(morning, evening);
    }
  }

  Future<void> _clearAllData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear all data?'),
        content: const Text('This will delete everything and take you back to the start. Are you sure?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: const Color(0xFFE53935)),
            child: const Text('Start over'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    await HiveService.clearAllData();
    ref.invalidate(profileProvider);

    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const OnboardingScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = HiveService.getProfile();
    if (profile == null) {
      return const Scaffold(
        body: Center(child: Text('No profile found')),
      );
    }

    final budget = HiveService.getBudgetSettings();
    final dayNumber = DateTime.now().difference(profile.createdAt).inDays + 1;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F2),
      body: Column(
        children: [
          Container(
            color: const Color(0xFF1B2D24),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                child: Column(
                  children: [
                    Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.arrow_back, color: Colors.white),
                        ),
                        Expanded(
                          child: Text(
                            'Settings',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 48),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 24,
                            backgroundColor: const Color(0xFFE8F5E0),
                            child: Text(
                              profile.name.isEmpty ? 'B' : profile.name[0].toUpperCase(),
                              style: const TextStyle(
                                color: Color(0xFF1B2D24),
                                fontWeight: FontWeight.w700,
                                fontSize: 18,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  profile.name,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF1B2D24),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Day $dayNumber of staying steady',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12,
                                    color: const Color(0xFF6B7A6E),
                                  ),
                                ),
                                Text(
                                  'Member since ${DateFormat('dd MMM yyyy').format(profile.createdAt)}',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12,
                                    color: const Color(0xFF6B7A6E),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              child: Column(
                children: [
                  _SectionCard(
                    title: 'PROFILE',
                    children: [
                      _SettingsTile(
                        icon: Icons.person_outline,
                        accent: const Color(0xFF2D5A3D),
                        title: 'Edit Name',
                        subtitle: profile.name,
                        onTap: () => _showInputSheet(
                          title: 'Edit Name',
                          initialValue: profile.name,
                          hint: 'Your name',
                          onSave: (value) async {
                            if (value.isEmpty) return;
                            await _saveProfile(_copyProfile(profile, name: value));
                          },
                        ),
                      ),
                      const Divider(height: 1),
                      _SettingsTile(
                        icon: Icons.calendar_today_outlined,
                        accent: const Color(0xFF2D5A3D),
                        title: 'Journey Started',
                        subtitle: DateFormat('dd MMM yyyy').format(profile.createdAt),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _SectionCard(
                    title: 'COMMITMENTS',
                    children: [
                      _SettingsTile(
                        icon: Icons.check_circle_outline,
                        accent: const Color(0xFF4CAF82),
                        title: 'Non-Negotiables',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const HabitsScreen(initialTab: 0)),
                        ),
                      ),
                      const Divider(height: 1),
                      _SettingsTile(
                        icon: Icons.psychology_outlined,
                        accent: const Color(0xFF4CAF82),
                        title: 'Brain Protection',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const HabitsScreen(initialTab: 1)),
                        ),
                      ),
                      const Divider(height: 1),
                      _SettingsTile(
                        icon: Icons.task_alt,
                        accent: const Color(0xFF4CAF82),
                        title: 'Daily Tasks',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const HabitsScreen(initialTab: 2)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _SectionCard(
                    title: 'MAKE IT YOURS',
                    children: [
                      _SettingsTile(
                        icon: Icons.mood_outlined,
                        accent: const Color(0xFFF4A824),
                        title: 'Mood Labels',
                        subtitle: profile.moodLabels.join(', '),
                        onTap: () => _showInputSheet(
                          title: 'Mood Labels',
                          initialValue: profile.moodLabels.join(', '),
                          hint: 'Lost, Low, Good, Energised',
                          onSave: (value) async {
                            final labels = value
                                .split(',')
                                .map((item) => item.trim())
                                .where((item) => item.isNotEmpty)
                                .toList();
                            if (labels.isEmpty) return;
                            await _saveProfile(_copyProfile(profile, moodLabels: labels));
                          },
                        ),
                      ),
                      const Divider(height: 1),
                      _SettingsTile(
                        icon: Icons.account_balance_wallet_outlined,
                        accent: const Color(0xFFF4A824),
                        title: 'Daily Budget',
                        subtitle: '${budget.currency}${budget.dailyBudget.toStringAsFixed(0)}',
                        onTap: () => _showInputSheet(
                          title: 'Daily Budget',
                          initialValue: budget.dailyBudget.toStringAsFixed(0),
                          hint: 'Enter daily budget',
                          keyboardType: TextInputType.number,
                          onSave: (value) async {
                            final amount = double.tryParse(value);
                            if (amount == null || amount <= 0) return;
                            await HiveService.saveBudgetSettings(
                              BudgetSettings(
                                dailyBudget: amount,
                                currency: budget.currency,
                                categories: budget.categories,
                              ),
                            );
                            if (mounted) setState(() {});
                          },
                        ),
                      ),
                      const Divider(height: 1),
                      _SettingsTile(
                        icon: Icons.currency_exchange,
                        accent: const Color(0xFFF4A824),
                        title: 'Currency',
                        subtitle: budget.currency,
                        onTap: () => _showInputSheet(
                          title: 'Currency Symbol',
                          initialValue: budget.currency,
                          hint: '₹',
                          onSave: (value) async {
                            if (value.isEmpty) return;
                            await HiveService.saveBudgetSettings(
                              BudgetSettings(
                                dailyBudget: budget.dailyBudget,
                                currency: value,
                                categories: budget.categories,
                              ),
                            );
                            if (mounted) setState(() {});
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _SectionCard(
                    title: 'NOTIFICATIONS',
                    children: [
                      _SettingsTile(
                        icon: Icons.notifications_outlined,
                        accent: const Color(0xFFE53935),
                        title: 'Daily Reminders',
                        trailing: Switch(
                          value: (profile.settings['dailyReminders'] as bool?) ?? true,
                          onChanged: (value) async {
                            final settings = {...profile.settings, 'dailyReminders': value};
                            final updated = _copyProfile(profile, settings: settings);
                            await _saveProfile(updated);

                            if (value) {
                              final morning = _settingsTime(updated, 'morningReminder', '8:00 AM');
                              final evening = _settingsTime(updated, 'eveningReminder', '10:00 PM');
                              await NotificationService.scheduleDailyNotifications(morning, evening);
                            } else {
                              await NotificationService.cancelAll();
                            }
                          },
                        ),
                        showChevron: false,
                      ),
                      const Divider(height: 1),
                      _SettingsTile(
                        icon: Icons.wb_sunny_outlined,
                        accent: const Color(0xFFE53935),
                        title: 'Morning Reminder',
                        subtitle: _timeLabel(context, _settingsTime(profile, 'morningReminder', '8:00 AM')),
                        onTap: () => _pickTime(profile, 'morningReminder', '8:00 AM'),
                      ),
                      const Divider(height: 1),
                      _SettingsTile(
                        icon: Icons.nights_stay_outlined,
                        accent: const Color(0xFFE53935),
                        title: 'Evening Reminder',
                        subtitle: _timeLabel(context, _settingsTime(profile, 'eveningReminder', '10:00 PM')),
                        onTap: () => _pickTime(profile, 'eveningReminder', '10:00 PM'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _SectionCard(
                    title: 'DATA',
                    children: [
                      _SettingsTile(
                        icon: Icons.upload_file_outlined,
                        accent: const Color(0xFF6B7A6E),
                        title: 'Export My Data',
                        onTap: _exportData,
                      ),
                      const Divider(height: 1),
                      _SettingsTile(
                        icon: Icons.download_outlined,
                        accent: const Color(0xFF6B7A6E),
                        title: 'Import Data',
                        onTap: _importData,
                      ),
                      const Divider(height: 1),
                      _SettingsTile(
                        icon: Icons.delete_outline,
                        accent: const Color(0xFF6B7A6E),
                        title: 'Clear All Data',
                        subtitle: 'Erase all local app data',
                        onTap: _clearAllData,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _SectionCard(
                    title: 'ABOUT',
                    children: [
                      const _SettingsTile(
                        icon: Icons.info_outline,
                        accent: Color(0xFF6B7A6E),
                        title: 'App Version',
                        subtitle: '1.0.0 (Build 1)',
                      ),
                      const Divider(height: 1),
                      _SettingsTile(
                        icon: Icons.star_outline,
                        accent: const Color(0xFF6B7A6E),
                        title: 'Rate Steady',
                        onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Coming when live')),
                        ),
                      ),
                      const Divider(height: 1),
                      const _SettingsTile(
                        icon: Icons.coffee_outlined,
                        accent: Color(0xFF6B7A6E),
                        title: 'Built with',
                        subtitle: 'Flutter · lots of coffee · and the belief that showing up is enough ☕',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SectionCard({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2EAE4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
            child: Text(
              title,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF6B7A6E),
                letterSpacing: 1.2,
              ),
            ),
          ),
          ...children,
        ],
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final Color accent;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool showChevron;

  const _SettingsTile({
    required this.icon,
    required this.accent,
    required this.title,
    this.subtitle,
    this.onTap,
    this.trailing,
    this.showChevron = true,
  });

  @override
  Widget build(BuildContext context) {
    final isClearAllData = title == 'Clear All Data';

    return Material(
      color: Colors.white,
      child: ListTile(
        onTap: onTap,
        leading: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: isClearAllData
                ? const Color(0xFFFFEBEE)
                : const Color(0xFF1B2D24).withOpacity(0.08),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            color: isClearAllData
                ? const Color(0xFFE53935)
                : const Color(0xFF1B2D24),
            size: 20,
          ),
        ),
        title: Text(
          title,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF1B2D24),
          ),
        ),
        subtitle: subtitle == null
            ? null
            : Text(
                subtitle!,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  color: const Color(0xFF6B7A6E),
                ),
              ),
        trailing: trailing ?? (onTap != null && showChevron ? const Icon(Icons.chevron_right, color: Color(0xFF6B7A6E)) : null),
      ),
    );
  }
}
