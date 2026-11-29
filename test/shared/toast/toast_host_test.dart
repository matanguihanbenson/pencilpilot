import 'package:flutter_test/flutter_test.dart';
import 'package:pencilpilot/shared/toast/toast_queue.dart';

import '../../support/toast_harness.dart';

void main() {
  testWidgets('the host renders queued toasts above the app', (tester) async {
    final ref = await pumpToastHarness(tester);

    expect(find.text('Drawing saved'), findsNothing);

    ref.read(toastQueueProvider.notifier).success('Drawing saved');
    await tester.pump();

    expect(find.text('Drawing saved'), findsOneWidget);
  });

  testWidgets('tapping Undo in the toast triggers the action', (tester) async {
    final ref = await pumpToastHarness(tester);
    var restored = false;

    ref.read(toastQueueProvider.notifier).success(
          'Drawing deleted',
          actionLabel: 'Undo',
          onAction: () => restored = true,
        );
    await tester.pump();

    expect(find.text('Undo'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pump();

    expect(restored, isTrue);
    expect(find.text('Drawing deleted'), findsNothing);
  });
}
