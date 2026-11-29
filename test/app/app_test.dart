import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pencilpilot/app/app.dart';

void main() {
  testWidgets('the app boots into the four-destination shell', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: PencilPilotApp()));

    expect(find.byType(NavigationBar), findsOneWidget);
    for (final label in <String>['Home', 'Library', 'Create', 'Gallery']) {
      expect(find.text(label), findsWidgets, reason: label);
    }
  });

  testWidgets('switching destination changes the visible tab', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: PencilPilotApp()));

    expect(find.text('Phase 0 scaffold'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.grid_view_outlined));
    await tester.pumpAndSettle();

    expect(find.text('Library'), findsWidgets);
    expect(find.text('Phase 0 scaffold'), findsOneWidget);
  });
}
