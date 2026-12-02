import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pencilpilot/core/state/catalog_state.dart';
import 'package:pencilpilot/features/gallery/gallery_screen.dart';
import 'package:pencilpilot/features/gallery/gallery_viewer_screen.dart';
import 'package:pencilpilot/shared/format/date_label.dart';

import '../../support/screen_harness.dart';

void main() {
  testWidgets('an empty gallery says so', (tester) async {
    await pumpScreen(tester, const GalleryScreen());

    expect(find.text('Gallery is empty'), findsOneWidget);
  });

  testWidgets('a saved drawing opens full screen on its own page', (tester) async {
    final ref = await pumpScreen(tester, const GalleryScreen());
    ref.read(drawingsProvider.notifier).save(title: 'Kitchen bowl');
    ref.read(drawingsProvider.notifier).save(title: 'House plant');
    await tester.pumpAndSettle();

    expect(find.text('Kitchen bowl'), findsOneWidget);
    expect(find.text('House plant'), findsOneWidget);

    await tester.tap(find.text('House plant'));
    await tester.pumpAndSettle();

    expect(find.byType(GalleryViewerScreen), findsOneWidget);
    expect(find.byType(PageView), findsOneWidget);
    expect(find.text('House plant'), findsOneWidget);
    expect(
      find.text(shortDateLabel(ref.read(drawingsProvider).first.createdAt)),
      findsOneWidget,
    );
  });

  testWidgets('a deleted drawing leaves the gallery', (tester) async {
    final ref = await pumpScreen(tester, const GalleryScreen());
    final drawing = ref.read(drawingsProvider.notifier).save(title: 'Kitchen bowl');
    await tester.pumpAndSettle();

    ref.read(drawingsProvider.notifier).softDelete(drawing.id);
    await tester.pumpAndSettle();

    expect(find.text('Gallery is empty'), findsOneWidget);
    expect(find.text('Kitchen bowl'), findsNothing);
  });
}
