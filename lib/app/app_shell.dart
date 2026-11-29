import 'package:flutter/material.dart';

import '../shared/widgets/phase_placeholder.dart';

typedef _Tab = ({String label, IconData icon, IconData selectedIcon});

/// The four bottom-navigation destinations from spec Section 3. Content inside
/// each destination is built in its feature phase; this shell only proves the
/// navigation contract and keeps the flow routes out of the tab bar.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  static const List<_Tab> _tabs = <_Tab>[
    (label: 'Home', icon: Icons.home_outlined, selectedIcon: Icons.home),
    (label: 'Library', icon: Icons.grid_view_outlined, selectedIcon: Icons.grid_view),
    (label: 'Create', icon: Icons.add_a_photo_outlined, selectedIcon: Icons.add_a_photo),
    (label: 'Gallery', icon: Icons.collections_outlined, selectedIcon: Icons.collections),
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
            for (final tab in AppShell._tabs) PhasePlaceholder(title: tab.label),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (index) => setState(() => _index = index),
        destinations: [
          for (final tab in AppShell._tabs)
            NavigationDestination(
              icon: Icon(tab.icon),
              selectedIcon: Icon(tab.selectedIcon),
              label: tab.label,
            ),
        ],
      ),
    );
  }
}
