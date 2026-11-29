import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pencilpilot/shared/toast/toast_message.dart';
import 'package:pencilpilot/shared/toast/toast_queue.dart';

class _RefCapture extends ConsumerWidget {
  const _RefCapture({required this.onRef});

  final void Function(WidgetRef ref) onRef;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    onRef(ref);
    return const SizedBox.shrink();
  }
}

Future<WidgetRef> _pumpQueue(WidgetTester tester) async {
  WidgetRef? captured;
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        home: _RefCapture(onRef: (ref) => captured = ref),
      ),
    ),
  );
  return captured!;
}

void main() {
  testWidgets('a success toast is queued and visible', (tester) async {
    final ref = await _pumpQueue(tester);

    ref.read(toastQueueProvider.notifier).success('Drawing saved');
    await tester.pump();

    final toasts = ref.read(toastQueueProvider);
    expect(toasts, hasLength(1));
    expect(toasts.single.kind, ToastKind.success);
    expect(toasts.single.message, 'Drawing saved');
  });

  testWidgets('only the newest three toasts are kept', (tester) async {
    final ref = await _pumpQueue(tester);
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
    final ref = await _pumpQueue(tester);
    final queue = ref.read(toastQueueProvider.notifier);
    var undone = false;

    queue.success('Drawing deleted', actionLabel: 'Undo', onAction: () => undone = true);
    await tester.pump();

    final id = ref.read(toastQueueProvider).single.id;
    queue.runAction(id);
    await tester.pump();

    expect(undone, isTrue);
    expect(ref.read(toastQueueProvider), isEmpty);
  });

  testWidgets('a toast dismisses itself after its visible window', (tester) async {
    final ref = await _pumpQueue(tester);
    ref.read(toastQueueProvider.notifier).info('Outlines reset');

    await tester.pump();
    expect(ref.read(toastQueueProvider), hasLength(1));

    await tester.pump(const Duration(seconds: 5));
    expect(ref.read(toastQueueProvider), isEmpty);
  });

  testWidgets('dismiss removes exactly one toast', (tester) async {
    final ref = await _pumpQueue(tester);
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
