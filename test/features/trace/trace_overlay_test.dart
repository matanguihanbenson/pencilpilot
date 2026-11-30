import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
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

  testWidgets('pan translates by the offset in stage pixels', (tester) async {
    final ref = await pumpTraceStage(tester);
    ref.read(traceSessionProvider.notifier).panBy(const Offset(40, 30));
    await tester.pump();

    expect(
      tester.getRect(find.byKey(templateKey)),
      rectMoreOrLessEquals(const Rect.fromLTWH(190, 205, 100, 50)),
    );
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

  testWidgets('translation stays outside rotation, so pan is not turned', (tester) async {
    final ref = await pumpTraceStage(tester);
    final controller = ref.read(traceSessionProvider.notifier);
    controller.rotateBy(math.pi / 2);
    controller.panBy(const Offset(40, 0));
    await tester.pump();

    // Translation applied inside the rotation would turn this pan onto the y
    // axis, which would put the 50x100 footprint at 175,190 instead.
    expect(
      tester.getRect(find.byKey(templateKey)),
      rectMoreOrLessEquals(const Rect.fromLTWH(215, 150, 50, 100)),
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

  testWidgets('rotation turns the template about the centre', (tester) async {
    final ref = await pumpTraceStage(tester);
    ref.read(traceSessionProvider.notifier).rotateBy(math.pi / 2);
    await tester.pump();

    // The 100x50 template becomes a 50x100 footprint around the same centre.
    final rect = tester.getRect(find.byKey(templateKey));
    expect(rect, rectMoreOrLessEquals(const Rect.fromLTWH(175, 150, 50, 100)));
    expect(rect.center, offsetMoreOrLessEquals(stageCentre));
  });

  testWidgets('horizontal flip mirrors the template about its centre', (tester) async {
    const markKey = ValueKey('template-mark');
    final ref = await pumpTraceStage(
      tester,
      template: const ColoredBox(
        key: templateKey,
        color: Colors.white,
        child: SizedBox(
          width: 100,
          height: 50,
          child: Align(
            alignment: Alignment.centerLeft,
            child: SizedBox(key: markKey, width: 20, height: 50),
          ),
        ),
      ),
    );

    // A mark on the template's left edge, so a mirror moves it to the right
    // edge instead of leaving a symmetric rect looking unchanged.
    expect(
      tester.getRect(find.byKey(markKey)),
      rectMoreOrLessEquals(const Rect.fromLTWH(150, 175, 20, 50)),
    );

    ref.read(traceSessionProvider.notifier).toggleFlip();
    await tester.pump();

    expect(
      tester.getRect(find.byKey(markKey)),
      rectMoreOrLessEquals(const Rect.fromLTWH(230, 175, 20, 50)),
    );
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

  testWidgets('the thirds grid toggles on and stays fixed while the overlay moves', (tester) async {
    final ref = await pumpTraceStage(tester);
    expect(find.byType(TraceGrid), findsNothing);

    ref.read(traceSessionProvider.notifier).toggleGrid();
    await tester.pump();

    expect(find.byType(TraceGrid), findsOneWidget);
    expect(tester.getRect(find.byType(TraceGrid)), rectMoreOrLessEquals(Offset.zero & stageSize));

    ref.read(traceSessionProvider.notifier).panBy(const Offset(40, 30));
    await tester.pump();

    // A guide for the whole stage is a setting, so it must not travel with the
    // transform the way the template does.
    expect(tester.getRect(find.byType(TraceGrid)), rectMoreOrLessEquals(Offset.zero & stageSize));
    expect(tester.getRect(find.byKey(templateKey)).left, greaterThan(150));
  });

  testWidgets('the grid paints over the template, not under it', (tester) async {
    final ref = await pumpTraceStage(
      tester,
      template: const ColoredBox(
        key: templateKey,
        color: Colors.black,
        child: SizedBox(width: 100, height: 50),
      ),
    );
    final controller = ref.read(traceSessionProvider.notifier);
    // Zoom until the template reaches the third line at 267, and make it opaque.
    // Under the template the line would then be invisible, which is the bug this
    // pins; a 0.5 opacity template would let either order show through.
    controller.setScale(3);
    controller.setOpacity(1);
    controller.toggleGrid();
    await tester.pump();

    final pixels = await stagePixels(tester);

    // The template spans 50 to 350, so both its interior and the guide fall in
    // the capture: black where the template is clear, guide colour on the line.
    expect(redAt(pixels, 200, 200), 0);
    expect(redAt(pixels, 266, 200), greaterThan(30));
  });

  testWidgets('the backdrop fills the stage under the overlay', (tester) async {
    await pumpTraceStage(tester);

    final backdrop = tester.getRect(find.byKey(backdropKey));
    expect(backdrop, rectMoreOrLessEquals(Offset.zero & stageSize));
    expect(tester.getRect(find.byKey(templateKey)).width, lessThan(backdrop.width));
  });
}

/// Renders the stage to raw pixels, so a test can judge what is on top instead
/// of inferring it from the widget tree.
Future<Uint8List> stagePixels(WidgetTester tester) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(stageBoundaryKey));
  final bytes = await tester.runAsync(() async {
    final image = await boundary.toImage();
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    image.dispose();
    return data!.buffer.asUint8List();
  });
  return bytes!;
}

/// Red channel at a stage pixel, opaque small numbers being all these tests need.
int redAt(Uint8List pixels, int x, int y) => pixels[(y * stageSize.width.toInt() + x) * 4];
