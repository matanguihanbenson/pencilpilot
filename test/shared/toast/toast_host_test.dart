import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pencilpilot/shared/toast/toast_host.dart';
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

void main() {
  testWidgets('the host renders queued toasts above the app', (tester) async {
    WidgetRef? captured;
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          builder: (context, child) => ToastHost(child: child ?? const SizedBox.shrink()),
          home: _RefCapture(onRef: (ref) => captured = ref),
        ),
      ),
    );

    expect(find.text('Drawing saved'), findsNothing);

    captured!.read(toastQueueProvider.notifier).success('Drawing saved');
    await tester.pump();

    expect(find.text('Drawing saved'), findsOneWidget);
  });

  testWidgets('tapping Undo in the toast triggers the action', (tester) async {
    WidgetRef? captured;
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          builder: (context, child) => ToastHost(child: child ?? const SizedBox.shrink()),
          home: _RefCapture(onRef: (ref) => captured = ref),
        ),
      ),
    );

    var restored = false;
    captured!.read(toastQueueProvider.notifier).success(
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
