import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pencilpilot/features/trace/state/trace_session_controller.dart';
import 'package:pencilpilot/features/trace/state/trace_session_state.dart';

import '../../support/ref_probe.dart';

Future<WidgetRef> _pumpScope(WidgetTester tester) async {
  WidgetRef? captured;
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(home: RefProbe(onRef: (ref) => captured = ref)),
    ),
  );
  return captured!;
}

void main() {
  testWidgets('the session starts at the default placement', (tester) async {
    final ref = await _pumpScope(tester);

    expect(ref.read(traceSessionProvider), const TraceSessionState());
  });

  testWidgets('controller calls land on the session state', (tester) async {
    final ref = await _pumpScope(tester);
    final controller = ref.read(traceSessionProvider.notifier);

    controller.panBy(const Offset(12, -4));
    controller.zoomBy(2);
    controller.rotateBy(0.5);
    controller.toggleFlip();
    controller.setOpacity(0.8);
    controller.toggleGrid();

    final session = ref.read(traceSessionProvider);
    expect(session.offset, const Offset(12, -4));
    expect(session.scale, 2);
    expect(session.rotation, closeTo(0.5, 1e-12));
    expect(session.flipped, isTrue);
    expect(session.opacity, 0.8);
    expect(session.showGrid, isTrue);
  });

  testWidgets('locking through the controller blocks transforms but not opacity', (tester) async {
    final ref = await _pumpScope(tester);
    final controller = ref.read(traceSessionProvider.notifier);

    controller.panBy(const Offset(10, 10));
    controller.toggleLock();
    controller.panBy(const Offset(50, 50));
    controller.zoomBy(3);
    controller.setOpacity(0.2);

    final session = ref.read(traceSessionProvider);
    expect(session.locked, isTrue);
    expect(session.offset, const Offset(10, 10));
    expect(session.scale, 1);
    expect(session.opacity, 0.2);
  });

  testWidgets('reset clears placement through the controller', (tester) async {
    final ref = await _pumpScope(tester);
    final controller = ref.read(traceSessionProvider.notifier);

    controller.panBy(const Offset(30, 30));
    controller.rotateBy(1);
    controller.reset();

    expect(ref.read(traceSessionProvider).isTransformed, isFalse);
  });
}
