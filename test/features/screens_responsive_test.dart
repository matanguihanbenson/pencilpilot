import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pencilpilot/features/gallery/gallery_screen.dart';
import 'package:pencilpilot/features/home/home_screen.dart';
import 'package:pencilpilot/features/lessons/lessons_screen.dart';
import 'package:pencilpilot/features/library/library_screen.dart';
import 'package:pencilpilot/features/paywall/paywall_screen.dart';
import 'package:pencilpilot/features/settings/settings_screen.dart';

import '../support/screen_harness.dart';

/// Every screen is built from the space it is given (rules.md section 12), so
/// each one is walked at a cover-size phone with the largest text setting and on
/// a wide tablet. A screen that picks its own pixel size fails here.
void main() {
  final screens = <String, Widget>{
    'home': const HomeScreen(),
    'library': const LibraryScreen(),
    'gallery': const GalleryScreen(),
    'lessons': const LessonsScreen(),
    'settings': const SettingsScreen(),
    'paywall': const PaywallScreen(),
  };

  screens.forEach((name, screen) {
    testWidgets('$name survives a cover-size phone at the largest text setting', (tester) async {
      await pumpScreen(tester, screen, surface: const Size(280, 640), textScale: 3);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull, reason: name);
      final scaffold = tester.getRect(find.byType(Scaffold).first);
      expect(scaffold.width, greaterThan(0));
      expect(scaffold.height, greaterThan(0));
    });

    testWidgets('$name lays out on a tablet in landscape', (tester) async {
      await pumpScreen(tester, screen, surface: const Size(1280, 800));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull, reason: name);
    });
  });
}
