import 'package:flutter_test/flutter_test.dart';
import 'package:pencilpilot/shared/toast/toast_message.dart';
import 'package:pencilpilot/shared/toast/toast_queue.dart';

import '../../support/toast_harness.dart';

void main() {
  testWidgets('a success toast is queued with its kind', (tester) async {
    final ref = await pumpToastHarness(tester);

    ref.read(toastQueueProvider.notifier).success('Drawing saved');
    await tester.pump();

    final toasts = ref.read(toastQueueProvider);
    expect(toasts, hasLength(1));
    expect(toasts.single.kind, ToastKind.success);
    expect(toasts.single.message, 'Drawing saved');
  });

  testWidgets('only the newest three toasts are kept', (tester) async {
    final ref = await pumpToastHarness(tester);
    final queue = ref.read(toastQueueProvider.notifier);

    queue.success('one');
    queue.success('two');
    queue.success('three');
    queue.success('four');
    await tester.pump();

    final toasts = ref.read(toastQueueProvider);
    expect(toasts, hasLength(3));
    expect(toasts.map((toast) => toast.message), <String>['two', 'three', 'four']);
  });

  testWidgets('undo runs the action and closes the toast', (tester) async {
    final ref = await pumpToastHarness(tester);
    final queue = ref.read(toastQueueProvider.notifier);
    var undone = false;

    queue.success('Drawing deleted', actionLabel: 'Undo', onAction: () => undone = true);
    await tester.pump();

    queue.runAction(ref.read(toastQueueProvider).single.id);
    await tester.pump();

    expect(undone, isTrue);
    expect(ref.read(toastQueueProvider), isEmpty);
  });

  testWidgets('an error toast stays longer than a success toast', (tester) async {
    final ref = await pumpToastHarness(tester);
    ref.read(toastQueueProvider.notifier).error('Purchase did not complete');

    await tester.pump();
    await tester.pump(const Duration(seconds: 5));
    expect(ref.read(toastQueueProvider), hasLength(1), reason: 'still visible at 5 s');

    await tester.pump(const Duration(seconds: 2));
    expect(ref.read(toastQueueProvider), isEmpty);
  });

  testWidgets('dismiss removes exactly one toast', (tester) async {
    final ref = await pumpToastHarness(tester);
    final queue = ref.read(toastQueueProvider.notifier);

    queue.success('first');
    queue.error('second');
    await tester.pump();

    queue.dismiss(ref.read(toastQueueProvider).first.id);
    await tester.pump();

    final remaining = ref.read(toastQueueProvider);
    expect(remaining, hasLength(1));
    expect(remaining.single.message, 'second');
  });
}
