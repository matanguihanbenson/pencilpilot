import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pencilpilot/core/models/guide_source.dart';
import 'package:pencilpilot/core/state/catalog_state.dart';
import 'package:pencilpilot/core/state/guide_provider.dart';
import 'package:pencilpilot/features/library/library_screen.dart';
import 'package:pencilpilot/shared/toast/toast_queue.dart';

import '../../support/screen_harness.dart';

void main() {
  testWidgets('an empty library says so', (tester) async {
    await pumpScreen(tester, const LibraryScreen());

    expect(find.text('Library is empty'), findsOneWidget);
    expect(find.byKey(librarySearchKey), findsOneWidget);
  });

  testWidgets('search keeps only the drawings whose title matches', (tester) async {
    final ref = await pumpScreen(tester, const LibraryScreen());
    ref.read(drawingsProvider.notifier).save(title: 'Kitchen bowl');
    ref.read(drawingsProvider.notifier).save(title: 'House plant');
    await tester.pumpAndSettle();

    expect(find.text('Kitchen bowl'), findsOneWidget);
    expect(find.text('House plant'), findsOneWidget);

    await tester.enterText(find.byKey(librarySearchKey), 'plant');
    await tester.pumpAndSettle();

    expect(find.text('House plant'), findsOneWidget);
    expect(find.text('Kitchen bowl'), findsNothing);

    await tester.enterText(find.byKey(librarySearchKey), 'nothing like this');
    await tester.pumpAndSettle();
    expect(find.text('No matches'), findsOneWidget);
  });

  testWidgets('deleting a drawing offers an undo that brings it back', (tester) async {
    final ref = await pumpScreen(tester, const LibraryScreen());
    ref.read(drawingsProvider.notifier).save(title: 'Kitchen bowl');
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();

    expect(ref.read(drawingsProvider).single.isDeleted, isTrue);
    expect(find.text('Library is empty'), findsOneWidget);

    final toast = ref.read(toastQueueProvider).single;
    expect(toast.actionLabel, 'Undo');

    ref.read(toastQueueProvider.notifier).runAction(toast.id);
    await tester.pumpAndSettle();

    expect(ref.read(drawingsProvider).single.isDeleted, isFalse);
    expect(find.text('Kitchen bowl'), findsOneWidget);
  });

  testWidgets('a drawing opens in the trace stage with its own guide', (tester) async {
    final ref = await pumpScreen(tester, const LibraryScreen());
    ref.read(drawingsProvider.notifier).save(title: 'House plant');
    await tester.pumpAndSettle();

    await tester.tap(find.text('House plant'));
    await tester.pumpAndSettle();

    expect(ref.read(traceGuideProvider)?.title, 'House plant');
    expect(ref.read(traceGuideProvider)?.motif, GuideMotif.rings);
  });
}
