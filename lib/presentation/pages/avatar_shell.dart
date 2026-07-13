import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../core/theme/avatar_colors.dart';
import 'cities_view.dart';
import 'dashboard_view.dart';
import 'map_home_view.dart';
import 'profile_view.dart';

class AvatarShell extends StatefulWidget {
  const AvatarShell({super.key});
  @override
  State<AvatarShell> createState() => _AvatarShellState();
}

class _AvatarShellState extends State<AvatarShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      const DashboardView(),
      const MapHomeView(),
      const CitiesView(),
      const ProfileView(),
    ];

    return Scaffold(
      extendBody: true,
      backgroundColor: Colors.transparent,
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: ColoredBox(
        color: Colors.transparent,
        child: SafeArea(
          minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: _GlassNavBar(index: _index, onChanged: (v) => setState(() => _index = v)),
        ),
      ),
    );
  }
}

class _GlassNavBar extends StatelessWidget {
  final int index;
  final ValueChanged<int> onChanged;
  const _GlassNavBar({required this.index, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
            boxShadow: [
              BoxShadow(color: Colors.black.withValues(alpha: 0.18), blurRadius: 30, offset: const Offset(0, 12)),
            ],
          ),
          child: NavigationBarTheme(
            data: NavigationBarThemeData(
              labelTextStyle: WidgetStateProperty.resolveWith(
                (states) => TextStyle(
                  color: states.contains(WidgetState.selected) ? AvatarColors.gold : AvatarColors.sand,
                  fontWeight: FontWeight.w600, fontSize: 12,
                ),
              ),
              iconTheme: WidgetStateProperty.resolveWith(
                (states) => IconThemeData(
                  color: states.contains(WidgetState.selected) ? AvatarColors.gold : AvatarColors.sand,
                ),
              ),
            ),
            child: NavigationBar(
              backgroundColor: Colors.transparent,
              surfaceTintColor: Colors.transparent,
              shadowColor: Colors.transparent,
              indicatorColor: Colors.white.withValues(alpha: 0.18),
              selectedIndex: index,
              onDestinationSelected: onChanged,
              height: 72,
              labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
              destinations: const [
                NavigationDestination(
                  icon: Icon(CupertinoIcons.square_grid_2x2),
                  selectedIcon: Icon(CupertinoIcons.square_grid_2x2_fill),
                  label: 'Home',
                ),
                NavigationDestination(
                  icon: Icon(CupertinoIcons.map),
                  selectedIcon: Icon(CupertinoIcons.map_fill),
                  label: 'Map',
                ),
                NavigationDestination(
                  icon: Icon(CupertinoIcons.building_2_fill),
                  selectedIcon: Icon(CupertinoIcons.building_2_fill),
                  label: 'Cities',
                ),
                NavigationDestination(
                  icon: Icon(CupertinoIcons.person_alt_circle),
                  selectedIcon: Icon(CupertinoIcons.person_alt_circle_fill),
                  label: 'Profile',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
