import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pencilpilot/features/trace/state/trace_session_controller.dart';
import 'package:pencilpilot/features/trace/state/trace_session_state.dart';
import 'package:pencilpilot/features/trace/widgets/trace_gesture_layer.dart';

import '../../support/trace_harness.dart';

/// The scale recognizer reports its values relative to the moment it accepts the
/// gesture, after touch slop, so a raw pinch cannot produce an exact absolute
/// factor. These tests therefore assert direction, clamping and reset, while the
/// exact arithmetic is covered by the state and overlay tests.
void main() {
  testWidgets('a one-finger drag pans and leaves scale and rotation alone', (tester) async {
    final ref = await pumpTraceStage(tester);

    await tester.dragFrom(stageCentre, const Offset(40, 30));
    await tester.pumpAndSettle();

    final session = ref.read(traceSessionProvider);
    expect(session.offset.dx, greaterThan(0));
    expect(session.offset.dy, greaterThan(0));
    expect(session.scale, 1);
    expect(session.rotation, 0);
  });

  testWidgets('a pinch out grows the overlay and a pinch in shrinks it', (tester) async {
    final ref = await pumpTraceStage(tester);

    final first = await tester.startGesture(const Offset(150, 200));
    final second = await tester.startGesture(const Offset(250, 200));
    await first.moveTo(const Offset(100, 200));
    await second.moveTo(const Offset(300, 200));
    await tester.pump();
    await first.up();
    await second.up();
    await tester.pumpAndSettle();

    final grown = ref.read(traceSessionProvider).scale;
    expect(grown, greaterThan(1));

    final third = await tester.startGesture(const Offset(100, 200));
    final fourth = await tester.startGesture(const Offset(300, 200));
    await third.moveTo(const Offset(180, 200));
    await fourth.moveTo(const Offset(220, 200));
    await tester.pump();
    await third.up();
    await fourth.up();
    await tester.pumpAndSettle();

    expect(ref.read(traceSessionProvider).scale, lessThan(grown));
  });

  testWidgets('a wide pinch stops at the working maximum', (tester) async {
    final ref = await pumpTraceStage(tester);

    // Spread in small steps so the recognizer accepts early, while the span is
    // still close to where the fingers started, and the reported factor can
    // climb past the maximum.
    final first = await tester.startGesture(const Offset(195, 200));
    final second = await tester.startGesture(const Offset(205, 200));
    for (var step = 0; step < 20; step++) {
      await first.moveBy(const Offset(-10, 0));
      await second.moveBy(const Offset(10, 0));
      await tester.pump();
    }
    await first.up();
    await second.up();
    await tester.pumpAndSettle();

    expect(ref.read(traceSessionProvider).scale, TraceSessionState.maxScale);
  });

  testWidgets('a two-finger turn rotates the overlay', (tester) async {
    final ref = await pumpTraceStage(tester);

    final first = await tester.startGesture(const Offset(100, 200));
    final second = await tester.startGesture(const Offset(300, 200));
    await first.moveTo(const Offset(200, 100));
    await second.moveTo(const Offset(200, 300));
    await tester.pump();
    await first.up();
    await second.up();
    await tester.pumpAndSettle();

    expect(ref.read(traceSessionProvider).rotation.abs(), greaterThan(0.5));
  });

  testWidgets('double tap resets the placement', (tester) async {
    final ref = await pumpTraceStage(tester);
    ref.read(traceSessionProvider.notifier).panBy(const Offset(60, 40));
    await tester.pump();

    await tester.tapAt(stageCentre);
    await tester.pump(const Duration(milliseconds: 60));
    await tester.tapAt(stageCentre);
    await tester.pumpAndSettle();

    expect(ref.read(traceSessionProvider).isTransformed, isFalse);
  });

  testWidgets('a locked overlay builds no gesture layer at all', (tester) async {
    final ref = await pumpTraceStage(tester);
    ref.read(traceSessionProvider.notifier).toggleLock();
    await tester.pump();

    expect(
      find.descendant(of: find.byType(TraceGestureLayer), matching: find.byType(GestureDetector)),
      findsNothing,
    );
  });

  testWidgets('dragging a locked overlay changes nothing and loses nothing', (tester) async {
    final ref = await pumpTraceStage(tester);
    final controller = ref.read(traceSessionProvider.notifier);
    controller.panBy(const Offset(20, 20));
    controller.toggleLock();
    await tester.pump();

    await tester.dragFrom(stageCentre, const Offset(-80, -60));
    await tester.pumpAndSettle();

    final session = ref.read(traceSessionProvider);
    expect(session.offset, const Offset(20, 20));
    expect(session.locked, isTrue);
  });

  testWidgets('double tap cannot reset a locked overlay', (tester) async {
    final ref = await pumpTraceStage(tester);
    final controller = ref.read(traceSessionProvider.notifier);
    controller.panBy(const Offset(30, 0));
    controller.toggleLock();
    await tester.pump();

    await tester.tapAt(stageCentre);
    await tester.pump(const Duration(milliseconds: 60));
    await tester.tapAt(stageCentre);
    await tester.pumpAndSettle();

    expect(ref.read(traceSessionProvider).offset, const Offset(30, 0));
  });

  testWidgets('unlocking restores dragging', (tester) async {
    final ref = await pumpTraceStage(tester);
    final controller = ref.read(traceSessionProvider.notifier);
    controller.toggleLock();
    await tester.pump();
    controller.toggleLock();
    await tester.pump();

    await tester.dragFrom(stageCentre, const Offset(30, 0));
    await tester.pumpAndSettle();

    expect(ref.read(traceSessionProvider).offset.dx, greaterThan(0));
  });

  testWidgets('the overlay renders from the session, not from cached gesture state', (tester) async {
    final ref = await pumpTraceStage(tester);

    await tester.dragFrom(stageCentre, const Offset(40, 30));
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byKey(templateKey)).left, greaterThan(150));

    // Reset reaches the screen through the controller alone. An overlay or layer
    // that kept its own copy of the transform would instead leave the template
    // where the gesture put it.
    ref.read(traceSessionProvider.notifier).reset();
    await tester.pump();

    expect(
      tester.getRect(find.byKey(templateKey)),
      rectMoreOrLessEquals(const Rect.fromLTWH(150, 175, 100, 50)),
    );
  });
}
