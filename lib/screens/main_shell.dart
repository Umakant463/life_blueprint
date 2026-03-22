import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/navigation_provider.dart';
import '../theme/app_colors.dart';
import 'dump/dump_screen.dart';
import 'roadmap/roadmap_screen.dart';
import 'rules/rules_screen.dart';
import 'today/today_screen.dart';
import 'week/week_screen.dart';

class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key});

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _TabData {
  const _TabData(this.label, this.icon);
  final String label;
  final IconData icon;
}

class _MainShellState extends ConsumerState<MainShell> {
  static const _tabs = <_TabData>[
    _TabData('Today', Icons.check_circle_outline),
    _TabData('Week', Icons.calendar_today_outlined),
    _TabData('Ideas', Icons.tips_and_updates_outlined),
    _TabData('Path', Icons.route_outlined),
    _TabData('Anchors', Icons.bookmark_outline),
  ];

  @override
  Widget build(BuildContext context) {
    final screens = [
      const TodayScreen(),
      const WeekScreen(),
      const DumpScreen(),
      const RoadmapScreen(),
      const RulesScreen(),
    ];

    final currentIndex = ref.watch(currentTabProvider);

    return Scaffold(
      body: SafeArea(
        top: false,
        child: IndexedStack(index: currentIndex, children: screens),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: NavigationBar(
          selectedIndex: currentIndex,
          backgroundColor: Colors.white,
          indicatorColor: AppColors.navy,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          onDestinationSelected: (index) {
            ref.read(currentTabProvider.notifier).state = index;
          },
          destinations: _tabs
              .map(
                (tab) => NavigationDestination(
                  icon: Icon(tab.icon),
                  label: tab.label,
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}
