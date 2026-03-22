import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../../models/brain_dump_item.dart';
import '../../models/user_profile.dart';
import '../../providers/dump_provider.dart';
import '../../screens/settings/settings_screen.dart';
import '../../services/hive_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/app_bottom_sheet.dart';

class DumpScreen extends ConsumerWidget {
  const DumpScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = HiveService.getProfile();
    final filteredItems = ref.watch(filteredDumpProvider);
    final searchQuery = ref.watch(dumpSearchProvider);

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
          _DumpHeader(profile: profile),
          Expanded(
            child: filteredItems.isEmpty && searchQuery.isEmpty
                ? _EmptyDumpState(onAddPressed: () => _openAddSheet(context, ref))
                : filteredItems.isEmpty && searchQuery.isNotEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(40),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.search_off,
                              size: 48,
                              color: Color(0xFFE2EAE4),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              "No ideas match your search",
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF6B7A6E),
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: filteredItems.length,
                        itemBuilder: (context, index) {
                          final monthKey = filteredItems.keys.elementAt(index);
                          final items = filteredItems[monthKey]!;

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Month header
                              Padding(
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                child: Row(
                                  children: [
                                    Text(
                                      _formatMonthKey(monthKey).toUpperCase(),
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF6B7A6E),
                                        letterSpacing: 1.5,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Container(
                                        height: 1,
                                        color: const Color(0xFFE2EAE4),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      "${items.length} ideas",
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 11,
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              // Items
                              ...items.map((item) => Padding(
                                    padding: const EdgeInsets.only(bottom: 10),
                                    child: _DumpItemCard(item: item),
                                  )),
                            ],
                          );
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.navy,
        icon: const Icon(Icons.add, color: Colors.white),
        label: Text(
          "Drop idea",
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        onPressed: () => _openAddSheet(context, ref),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  String _formatMonthKey(String monthKey) {
    final parts = monthKey.split('-');
    final year = int.parse(parts[0]);
    final month = int.parse(parts[1]);
    final date = DateTime(year, month);
    return DateFormat('MMMM yyyy').format(date);
  }

  void _openAddSheet(BuildContext context, WidgetRef ref) {
    final textController = TextEditingController();
    final tagsController = TextEditingController();
    final selectedImages = <String>[];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
          ),
          child: Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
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
                const Text(
                  "Drop an idea",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1B2D24),
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  "Don't overthink it. Just get it out.",
                  style: TextStyle(
                    fontSize: 13,
                    color: Color(0xFF6B7A6E),
                  ),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: textController,
                  maxLines: 4,
                  minLines: 3,
                  autofocus: true,
                  style: const TextStyle(
                    color: Color(0xFF1B2D24),
                    fontSize: 15,
                  ),
                  decoration: InputDecoration(
                    hintText: "What's on your mind?",
                    hintStyle: const TextStyle(
                      color: Color(0xFF6B7A6E),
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
                        color: Color(0xFF1B2D24),
                        width: 1.5,
                      ),
                    ),
                    contentPadding: const EdgeInsets.all(16),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: tagsController,
                  style: const TextStyle(
                    color: Color(0xFF1B2D24),
                    fontSize: 13,
                  ),
                  decoration: InputDecoration(
                    hintText: "Tags: work, health, money...",
                    hintStyle: const TextStyle(
                      color: Color(0xFF6B7A6E),
                    ),
                    prefixIcon: const Icon(
                      Icons.tag,
                      size: 18,
                      color: Color(0xFF6B7A6E),
                    ),
                    filled: true,
                    fillColor: const Color(0xFFF5F7F2),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    OutlinedButton.icon(
                      icon: const Icon(
                        Icons.add_photo_alternate,
                        size: 18,
                        color: Color(0xFF1B2D24),
                      ),
                      label: const Text(
                        "Photo",
                        style: TextStyle(
                          color: Color(0xFF1B2D24),
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(
                          color: Color(0xFF1B2D24),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                      onPressed: () async {
                        showModalBottomSheet(
                          context: ctx,
                          backgroundColor: Colors.white,
                          builder: (pickerCtx) => Container(
                            color: Colors.white,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ListTile(
                                  leading: const Icon(Icons.camera, color: Color(0xFF1B2D24)),
                                  title: Text(
                                    "Camera",
                                    style: GoogleFonts.plusJakartaSans(color: const Color(0xFF1B2D24)),
                                  ),
                                  onTap: () async {
                                    Navigator.of(pickerCtx).pop();
                                    final picker = ImagePicker();
                                    final pickedFile = await picker.pickImage(source: ImageSource.camera);
                                    if (pickedFile != null) {
                                      setModalState(() {
                                        selectedImages.add(pickedFile.path);
                                      });
                                    }
                                  },
                                ),
                                ListTile(
                                  leading: const Icon(Icons.photo_library, color: Color(0xFF1B2D24)),
                                  title: Text(
                                    "Gallery",
                                    style: GoogleFonts.plusJakartaSans(color: const Color(0xFF1B2D24)),
                                  ),
                                  onTap: () async {
                                    Navigator.of(pickerCtx).pop();
                                    final picker = ImagePicker();
                                    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
                                    if (pickedFile != null) {
                                      setModalState(() {
                                        selectedImages.add(pickedFile.path);
                                      });
                                    }
                                  },
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1B2D24),
                          foregroundColor: Colors.white,
                          minimumSize: const Size(double.infinity, 52),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          elevation: 0,
                        ),
                        onPressed: () {
                          final text = textController.text.trim();
                          final tagsText = tagsController.text.trim();
                          final tags = tagsText.isNotEmpty
                              ? tagsText
                                  .split(',')
                                  .map((tag) => tag.trim().toLowerCase())
                                  .where((tag) => tag.isNotEmpty)
                                  .toList()
                              : <String>[];

                          if (text.isEmpty) return;

                          ref.read(dumpProvider.notifier).addItem(
                                text: text,
                                imagePaths: selectedImages,
                                tags: tags,
                              );

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                "Idea dropped. It's safe here.",
                                style: GoogleFonts.plusJakartaSans(color: Colors.white),
                              ),
                              backgroundColor: AppColors.navy,
                            ),
                          );

                          Navigator.of(ctx).pop();
                        },
                        child: const Text(
                          "Drop it →",
                          style: TextStyle(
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
      ),
    );
  }
}

class _DumpHeader extends ConsumerWidget {
  final UserProfile profile;

  const _DumpHeader({required this.profile});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final searchController = TextEditingController();
    final searchQuery = ref.watch(dumpSearchProvider);

    // Update controller when provider changes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (searchController.text != searchQuery) {
        searchController.text = searchQuery;
      }
    });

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
                "Ideas",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                "Drop every idea here.\nNothing gets lost.",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  color: Colors.white.withOpacity(0.6),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.15),
                  ),
                ),
                child: TextField(
                  controller: searchController,
                  onChanged: (value) => ref.read(dumpSearchProvider.notifier).state = value,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  decoration: InputDecoration(
                    hintText: "Search ideas...",
                    hintStyle: TextStyle(
                      color: Colors.white.withOpacity(0.5),
                      fontSize: 14,
                    ),
                    prefixIcon: Icon(
                      Icons.search,
                      color: Colors.white.withOpacity(0.6),
                      size: 20,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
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

class _EmptyDumpState extends StatelessWidget {
  final VoidCallback onAddPressed;

  const _EmptyDumpState({required this.onAddPressed});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFE2EAE4), width: 1),
            ),
            child: Column(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F5E0),
                    borderRadius: BorderRadius.circular(32),
                  ),
                  child: const Icon(
                    Icons.tips_and_updates_outlined,
                    size: 32,
                    color: Color(0xFF2D5A3D),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  "Your ideas board is empty.",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  "Tap + to drop any idea, thought, or\nthing you want to explore later.\nIt won't disappear.",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    color: AppColors.textMuted,
                    height: 1.6,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: onAddPressed,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.navy,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.add, size: 18, color: Colors.white),
                      const SizedBox(width: 8),
                      Text(
                        "Drop your first idea",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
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
    );
  }
}

class _DumpItemCard extends ConsumerWidget {
  final BrainDumpItem item;

  const _DumpItemCard({required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _showItemDetail(context, ref, item),
        borderRadius: BorderRadius.circular(14),
        child: Container(
        decoration: BoxDecoration(
          color: item.isActedOn ? const Color(0xFFF0FDF4) : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: item.isActedOn ? const Color(0xFF86EFAC) : const Color(0xFFE2EAE4),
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
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top row: text + menu
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    item.text,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      color: item.isActedOn ? const Color(0xFF2D5A3D) : AppColors.navy,
                      height: 1.5,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () => _showItemOptions(context, item),
                  child: const Icon(
                    Icons.more_vert,
                    size: 18,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
            // Images
            if (item.imagePaths.isNotEmpty) ...[
              const SizedBox(height: 10),
              SizedBox(
                height: 64,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: item.imagePaths.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.file(
                          File(item.imagePaths[index]),
                          width: 64,
                          height: 64,
                          fit: BoxFit.cover,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
            // Tags
            if (item.tags.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: item.tags.map((tag) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F5E0),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      "#$tag",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF2D5A3D),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
            // Bottom row: date + status
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  DateFormat('MMM d, h:mm a').format(item.createdAt),
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    color: AppColors.textMuted,
                  ),
                ),
                if (item.isActedOn)
                  Row(
                    children: [
                      const Icon(
                        Icons.check_circle,
                        size: 12,
                        color: Color(0xFF2D5A3D),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        "Acting on this",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF2D5A3D),
                        ),
                      ),
                    ],
                  )
                else
                  Text(
                    "Parked",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      color: AppColors.textMuted,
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

  void _showItemOptions(BuildContext context, BrainDumpItem item) {
    AppBottomSheet.show<void>(
      context,
      _ItemOptionsSheet(item: item),
    );
  }

  void _showItemDetail(BuildContext context, WidgetRef ref, BrainDumpItem item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.4,
        maxChildSize: 0.92,
        expand: false,
        builder: (ctx, scrollController) => SingleChildScrollView(
          controller: scrollController,
          child: Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
            child: _ItemDetailSheet(item: item),
          ),
        ),
      ),
    );
  }
}

class _ItemOptionsSheet extends ConsumerWidget {
  final BrainDumpItem item;

  const _ItemOptionsSheet({required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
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
            "Options",
            style: GoogleFonts.plusJakartaSans(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.navy,
            ),
          ),
          const SizedBox(height: 16),
          ListTile(
            leading: Icon(
              item.isActedOn ? Icons.undo : Icons.check_circle_outline,
              color: const Color(0xFF4CAF82),
            ),
            title: Text(
              item.isActedOn ? "Mark as parked" : "Mark as acting on this",
              style: GoogleFonts.plusJakartaSans(
                color: const Color(0xFF1B2D24),
                fontSize: 15,
              ),
            ),
            onTap: () {
              ref.read(dumpProvider.notifier).toggleActedOn(item.id);
              Navigator.of(context).pop();
            },
          ),
          ListTile(
            leading: const Icon(
              Icons.add_photo_alternate_outlined,
              color: Color(0xFF2D5A3D),
            ),
            title: Text(
              "Add photo",
              style: GoogleFonts.plusJakartaSans(
                color: const Color(0xFF1B2D24),
                fontSize: 15,
              ),
            ),
            onTap: () async {
              final picker = ImagePicker();
              final pickedFile = await picker.pickImage(source: ImageSource.gallery);
              if (pickedFile != null) {
                ref.read(dumpProvider.notifier).addImageToItem(item.id, pickedFile.path);
              }
              if (context.mounted) Navigator.of(context).pop();
            },
          ),
          ListTile(
            leading: const Icon(
              Icons.delete_outline,
              color: Color(0xFFE53935),
            ),
            title: const Text("Delete idea"),
            titleTextStyle: TextStyle(
              color: const Color(0xFFE53935),
              fontSize: 15,
            ),
            onTap: () {
              showDialog(
                context: context,
                builder: (dialogContext) => AlertDialog(
                  title: const Text("Delete idea?"),
                  content: const Text("This action cannot be undone."),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      child: const Text("Cancel"),
                    ),
                    TextButton(
                      onPressed: () {
                        ref.read(dumpProvider.notifier).deleteItem(item.id);
                        Navigator.of(dialogContext).pop();
                        Navigator.of(context).pop();
                      },
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFFE53935),
                      ),
                      child: const Text("Delete"),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ItemDetailSheet extends ConsumerStatefulWidget {
  final BrainDumpItem item;

  const _ItemDetailSheet({required this.item});

  @override
  ConsumerState<_ItemDetailSheet> createState() => _ItemDetailSheetState();
}

class _ItemDetailSheetState extends ConsumerState<_ItemDetailSheet> {
  late TextEditingController _textController;
  late TextEditingController _tagController;
  late List<String> _currentTags;
  Timer? _textSaveDebounce;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(text: widget.item.text);
    _tagController = TextEditingController();
    _currentTags = List.from(widget.item.tags);
  }

  @override
  void dispose() {
    _textSaveDebounce?.cancel();
    _textController.dispose();
    _tagController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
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
        TextField(
          controller: _textController,
          maxLines: null,
          keyboardType: TextInputType.multiline,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 16,
            color: const Color(0xFF1B2D24),
            height: 1.6,
          ),
          cursorColor: const Color(0xFF1B2D24),
          decoration: InputDecoration(
            hintText: "Capture your idea...",
            hintStyle: GoogleFonts.plusJakartaSans(
              color: const Color(0xFF1B2D24).withOpacity(0.5),
              fontSize: 15,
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
                color: Color(0xFF1B2D24),
                width: 1.5,
              ),
            ),
            contentPadding: const EdgeInsets.all(14),
          ),
          onChanged: _updateText,
        ),
        if (widget.item.imagePaths.isNotEmpty) ...[
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: widget.item.imagePaths.length,
            itemBuilder: (context, index) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.file(
                  File(widget.item.imagePaths[index]),
                  fit: BoxFit.cover,
                ),
              );
            },
          ),
        ],
        if (_currentTags.isNotEmpty) ...[
          const SizedBox(height: 16),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: _currentTags.map((tag) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E0),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  "#$tag",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF2D5A3D),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _tagController,
                style: GoogleFonts.plusJakartaSans(
                  color: const Color(0xFF1B2D24),
                  fontSize: 14,
                ),
                cursorColor: const Color(0xFF1B2D24),
                decoration: InputDecoration(
                  hintText: "Add a tag...",
                  hintStyle: GoogleFonts.plusJakartaSans(
                    color: const Color(0xFF1B2D24).withOpacity(0.5),
                  ),
                  filled: true,
                  fillColor: const Color(0xFFF5F7F2),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                onSubmitted: _addTag,
              ),
            ),
            const SizedBox(width: 10),
            IconButton(
              icon: const Icon(
                Icons.add_circle_outlined,
                color: Color(0xFF2D5A3D),
              ),
              onPressed: () => _addTag(_tagController.text),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () async {
                  final picker = ImagePicker();
                  final pickedFile = await picker.pickImage(source: ImageSource.gallery);
                  if (pickedFile != null) {
                    ref.read(dumpProvider.notifier).addImageToItem(widget.item.id, pickedFile.path);
                  }
                },
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.navy),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: const Text("Add Photo"),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ElevatedButton(
                onPressed: () {
                  ref.read(dumpProvider.notifier).toggleActedOn(widget.item.id);
                  Navigator.of(context).pop();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.navy,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: Text(
                  widget.item.isActedOn ? "Mark Parked" : "Acting on this",
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _addTag(String tagText) {
    final tag = tagText.trim().toLowerCase();
    if (tag.isNotEmpty && !_currentTags.contains(tag)) {
      setState(() {
        _currentTags.add(tag);
      });
      _persistItem(tags: _currentTags);
      _tagController.clear();
    }
  }

  void _updateText(String value) {
    _textSaveDebounce?.cancel();
    _textSaveDebounce = Timer(const Duration(milliseconds: 250), () {
      _persistItem(text: value);
    });
  }

  void _persistItem({String? text, List<String>? tags}) {
    final updatedItem = widget.item.copyWith(
      text: text ?? _textController.text,
      tags: tags ?? _currentTags,
    );
    ref.read(dumpProvider.notifier).updateItem(updatedItem);
  }
}

class _AddIdeaSheet extends ConsumerStatefulWidget {
  final WidgetRef ref;

  const _AddIdeaSheet({required this.ref});

  @override
  ConsumerState<_AddIdeaSheet> createState() => _AddIdeaSheetState();
}

class _AddIdeaSheetState extends ConsumerState<_AddIdeaSheet> {
  final _textController = TextEditingController();
  final _tagsController = TextEditingController();
  final List<String> _selectedImages = [];

  @override
  void dispose() {
    _textController.dispose();
    _tagsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        color: Colors.white,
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
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Drop an idea",
              style: GoogleFonts.plusJakartaSans(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.navy,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              "Don't overthink it. Just get it out.",
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _textController,
              maxLines: 4,
              minLines: 3,
              autofocus: true,
              cursorColor: const Color(0xFF1B2D24),
              decoration: InputDecoration(
                hintText: "What's on your mind?",
                hintStyle: GoogleFonts.plusJakartaSans(
                  color: const Color(0xFF1B2D24).withOpacity(0.5),
                ),
                filled: true,
                fillColor: const Color(0xFFF5F7F2),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFF1B2D24), width: 1.5),
                ),
                contentPadding: const EdgeInsets.all(16),
              ),
              style: GoogleFonts.plusJakartaSans(
                fontSize: 15,
                color: AppColors.navy,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _tagsController,
              cursorColor: const Color(0xFF1B2D24),
              decoration: InputDecoration(
                hintText: "Tags: work, health, money...",
                hintStyle: GoogleFonts.plusJakartaSans(
                  color: const Color(0xFF1B2D24).withOpacity(0.5),
                ),
                prefixIcon: const Icon(
                  Icons.tag,
                  size: 18,
                  color: AppColors.textMuted,
                ),
                filled: true,
                fillColor: const Color(0xFFF5F7F2),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                color: AppColors.navy,
              ),
            ),
            const SizedBox(height: 12),
            if (_selectedImages.isNotEmpty)
              SizedBox(
                height: 80,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _selectedImages.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.file(
                              File(_selectedImages[index]),
                              width: 80,
                              height: 80,
                              fit: BoxFit.cover,
                            ),
                          ),
                          Positioned(
                            top: 4,
                            right: 4,
                            child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  _selectedImages.removeAt(index);
                                });
                              },
                              child: Container(
                                width: 20,
                                height: 20,
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.5),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.close,
                                  size: 12,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.add_photo_alternate, size: 18),
                    label: const Text("Photo"),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.navy),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: _pickImage,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.navy,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: _textController.text.trim().isNotEmpty ? _saveIdea : null,
                    child: Text(
                      "Drop it →",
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

  void _pickImage() async {
    AppBottomSheet.show<void>(
      context,
      Container(
        color: Colors.white,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera, color: Color(0xFF1B2D24)),
              title: Text(
                "Camera",
                style: GoogleFonts.plusJakartaSans(color: const Color(0xFF1B2D24)),
              ),
              onTap: () async {
                Navigator.of(context).pop();
                final picker = ImagePicker();
                final pickedFile = await picker.pickImage(source: ImageSource.camera);
                if (pickedFile != null) {
                  setState(() {
                    _selectedImages.add(pickedFile.path);
                  });
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library, color: Color(0xFF1B2D24)),
              title: Text(
                "Gallery",
                style: GoogleFonts.plusJakartaSans(color: const Color(0xFF1B2D24)),
              ),
              onTap: () async {
                Navigator.of(context).pop();
                final picker = ImagePicker();
                final pickedFile = await picker.pickImage(source: ImageSource.gallery);
                if (pickedFile != null) {
                  setState(() {
                    _selectedImages.add(pickedFile.path);
                  });
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  void _saveIdea() {
    final text = _textController.text.trim();
    final tagsText = _tagsController.text.trim();
    final tags = tagsText.isNotEmpty
        ? tagsText.split(',').map((t) => t.trim().toLowerCase()).where((t) => t.isNotEmpty).toList()
        : <String>[];

    widget.ref.read(dumpProvider.notifier).addItem(
      text: text,
      imagePaths: _selectedImages,
      tags: tags,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          "Idea dropped. It's safe here.",
          style: GoogleFonts.plusJakartaSans(color: Colors.white),
        ),
        backgroundColor: AppColors.navy,
      ),
    );

    Navigator.of(context).pop();
  }
}