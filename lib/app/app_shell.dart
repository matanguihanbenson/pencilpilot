import 'package:flutter/material.dart';

import '../features/account/profile_screen.dart';
import '../features/gallery/gallery_screen.dart';
import '../features/home/home_screen.dart';
import '../features/library/library_screen.dart';
import '../features/outline/outline_studio_screen.dart';

typedef _Tab = ({String label, IconData icon, IconData selectedIcon});

/// The bottom-navigation destinations. Each tab is its own feature screen, and the flow routes (lessons, paywall, settings, trace)
/// stay out of the tab bar so a tab always keeps its place.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  static const List<_Tab> _tabs = <_Tab>[
    (label: 'Home', icon: Icons.home_outlined, selectedIcon: Icons.home),
    (label: 'Library', icon: Icons.grid_view_outlined, selectedIcon: Icons.grid_view),
    (label: 'Create', icon: Icons.add_a_photo_outlined, selectedIcon: Icons.add_a_photo),
    (label: 'Gallery', icon: Icons.collections_outlined, selectedIcon: Icons.collections),
    (label: 'Profile', icon: Icons.person_outline, selectedIcon: Icons.person),
  ];

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: const <Widget>[
          HomeScreen(),
          LibraryScreen(),
          OutlineStudioScreen(),
          GalleryScreen(),
          ProfileScreen(),
        ],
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
