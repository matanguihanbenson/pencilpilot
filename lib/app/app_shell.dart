import 'package:flutter/material.dart';

import '../shared/widgets/phase_placeholder.dart';

/// The four bottom-navigation destinations from spec Section 3. Content inside
/// each destination is built in its feature phase; this shell only proves the
/// navigation contract and keeps the flow routes out of the tab bar.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  static const _destinations = <_Destination>[
    _Destination(label: 'Home', icon: Icons.home_outlined, selectedIcon: Icons.home),
    _Destination(label: 'Library', icon: Icons.grid_view_outlined, selectedIcon: Icons.grid_view),
    _Destination(label: 'Create', icon: Icons.add_a_photo_outlined, selectedIcon: Icons.add_a_photo),
    _Destination(label: 'Gallery', icon: Icons.collections_outlined, selectedIcon: Icons.collections),
  ];

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: _index,
          children: [
            for (final destination in AppShell._destinations)
              PhasePlaceholder(title: destination.label),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (index) => setState(() => _index = index),
        destinations: [
          for (final destination in AppShell._destinations)
            NavigationDestination(
              icon: Icon(destination.icon),
              selectedIcon: Icon(destination.selectedIcon),
              label: destination.label,
            ),
        ],
      ),
    );
  }
}

@immutable
class _Destination {
  const _Destination({required this.label, required this.icon, required this.selectedIcon});

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}
