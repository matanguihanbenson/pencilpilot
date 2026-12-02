import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pencilpilot/app/app.dart';
import 'package:pencilpilot/features/home/home_screen.dart';
import 'package:pencilpilot/features/library/library_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  testWidgets('the app boots into the five-destination shell', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: PencilPilotApp()));

    expect(find.byType(NavigationBar), findsOneWidget);
    for (final label in <String>['Home', 'Library', 'Create', 'Gallery', 'Profile']) {
      expect(find.text(label), findsWidgets, reason: label);
    }
    expect(find.byKey(homeStartTracingKey), findsOneWidget);
  });

  testWidgets('switching destination shows that destination', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: PencilPilotApp()));

    await tester.tap(find.byIcon(Icons.grid_view_outlined));
    await tester.pumpAndSettle();

    expect(find.byType(LibraryScreen), findsOneWidget);
    expect(find.text('Library is empty'), findsOneWidget);
  });

  testWidgets('create opens the outline studio', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: PencilPilotApp()));

    await tester.tap(find.byIcon(Icons.add_a_photo_outlined));
    await tester.pumpAndSettle();

    expect(find.text('Outline Studio'), findsOneWidget);
  });
}
