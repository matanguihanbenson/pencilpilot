import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pencilpilot/features/trace/state/trace_session_controller.dart';
import 'package:pencilpilot/features/trace/widgets/trace_grid.dart';

import '../../support/trace_harness.dart';

void main() {
  testWidgets('starts centred at full size', (tester) async {
    await pumpTraceStage(tester);

    expect(
      tester.getRect(find.byKey(templateKey)),
      rectMoreOrLessEquals(const Rect.fromLTWH(150, 175, 100, 50)),
    );
  });

  testWidgets('pan translates by the offset without scaling it', (tester) async {
    final ref = await pumpTraceStage(tester);
    ref.read(traceSessionProvider.notifier).panBy(const Offset(40, 30));
    await tester.pump();

    expect(
      tester.getRect(find.byKey(templateKey)),
      rectMoreOrLessEquals(const Rect.fromLTWH(190, 205, 100, 50)),
    );
  });

  testWidgets('scale grows about the centre and leaves the centre put', (tester) async {
    final ref = await pumpTraceStage(tester);
    ref.read(traceSessionProvider.notifier).setScale(2);
    await tester.pump();

    final rect = tester.getRect(find.byKey(templateKey));
    expect(rect, rectMoreOrLessEquals(const Rect.fromLTWH(100, 150, 200, 100)));
    expect(rect.center, offsetMoreOrLessEquals(stageCentre));
  });

  testWidgets('translation stays outside scale, so pan is not multiplied', (tester) async {
    final ref = await pumpTraceStage(tester);
    final controller = ref.read(traceSessionProvider.notifier);
    controller.setScale(2);
    controller.panBy(const Offset(40, 30));
    await tester.pump();

    // Scale applied outside the translation would move this by 80 and 60.
    expect(
      tester.getRect(find.byKey(templateKey)),
      rectMoreOrLessEquals(const Rect.fromLTWH(140, 180, 200, 100)),
    );
  });

  testWidgets('rotation turns the template about the centre', (tester) async {
    final ref = await pumpTraceStage(tester);
    ref.read(traceSessionProvider.notifier).rotateBy(math.pi / 2);
    await tester.pump();

    // The 100x50 template becomes a 50x100 footprint around the same centre.
    final rect = tester.getRect(find.byKey(templateKey));
    expect(rect, rectMoreOrLessEquals(const Rect.fromLTWH(175, 150, 50, 100)));
    expect(rect.center, offsetMoreOrLessEquals(stageCentre));
  });

  testWidgets('horizontal flip mirrors through the scale matrix', (tester) async {
    final ref = await pumpTraceStage(tester);

    Iterable<Transform> transforms() => tester.widgetList<Transform>(
          find.ancestor(of: find.byKey(templateKey), matching: find.byType(Transform)),
        );

    expect(transforms().any((transform) => transform.transform.storage[0] < 0), isFalse);

    ref.read(traceSessionProvider.notifier).toggleFlip();
    await tester.pump();

    expect(transforms().any((transform) => transform.transform.storage[0] < 0), isTrue);
    expect(tester.getRect(find.byKey(templateKey)).center, offsetMoreOrLessEquals(stageCentre));
  });

  testWidgets('opacity follows the session', (tester) async {
    final ref = await pumpTraceStage(tester);

    Opacity opacityOf() => tester.widget<Opacity>(
          find.ancestor(of: find.byKey(templateKey), matching: find.byType(Opacity)).first,
        );

    expect(opacityOf().opacity, 0.5);

    ref.read(traceSessionProvider.notifier).setOpacity(0.9);
    await tester.pump();

    expect(opacityOf().opacity, 0.9);
  });

  testWidgets('the thirds grid is off by default and toggles on', (tester) async {
    final ref = await pumpTraceStage(tester);
    expect(find.byType(TraceGrid), findsNothing);

    ref.read(traceSessionProvider.notifier).toggleGrid();
    await tester.pump();

    expect(find.byType(TraceGrid), findsOneWidget);
  });

  testWidgets('the backdrop fills the stage under the overlay', (tester) async {
    await pumpTraceStage(tester);

    final backdrop = tester.getRect(find.byKey(backdropKey));
    expect(backdrop, rectMoreOrLessEquals(Offset.zero & stageSize));
    expect(tester.getRect(find.byKey(templateKey)).width, lessThan(backdrop.width));
  });
}
