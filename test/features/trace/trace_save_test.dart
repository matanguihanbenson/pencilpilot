import 'package:flutter_test/flutter_test.dart';
import 'package:pencilpilot/core/models/guide_source.dart';
import 'package:pencilpilot/core/state/catalog_state.dart';
import 'package:pencilpilot/core/state/guide_provider.dart';
import 'package:pencilpilot/features/trace/trace_screen.dart';
import 'package:pencilpilot/shared/toast/toast_queue.dart';

import '../../support/screen_harness.dart';

void main() {
  testWidgets('saving from the trace stage adds a drawing with an undo', (tester) async {
    final ref = await pumpScreen(tester, const TraceScreen());

    await tester.tap(find.byKey(traceSaveKey));
    await tester.pumpAndSettle();

    final saved = ref.read(drawingsProvider).single;
    expect(saved.title, 'Untitled drawing');
    expect(saved.isDeleted, isFalse);

    final toast = ref.read(toastQueueProvider).single;
    expect(toast.actionLabel, 'Undo');
    ref.read(toastQueueProvider.notifier).runAction(toast.id);
    await tester.pumpAndSettle();

    expect(ref.read(drawingsProvider).single.isDeleted, isTrue);
  });

  testWidgets('a saved drawing is named after the guide being traced', (tester) async {
    final ref = await pumpScreen(tester, const TraceScreen());
    ref.read(traceGuideProvider.notifier).show(
          const GuideSource.motif(title: 'House plant', motif: GuideMotif.rings),
        );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(traceSaveKey));
    await tester.pumpAndSettle();

    expect(ref.read(drawingsProvider).single.title, 'House plant');
  });
}
