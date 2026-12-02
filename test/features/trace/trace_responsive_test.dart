import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pencilpilot/features/trace/state/trace_session_controller.dart';
import 'package:pencilpilot/features/trace/state/trace_session_state.dart';
import 'package:pencilpilot/features/trace/widgets/trace_controls.dart';
import 'package:pencilpilot/features/trace/widgets/trace_stage.dart';

import '../../support/trace_screen_harness.dart';

/// The responsive rule (rules.md section 12) is about the space a screen is
/// given, so these tests walk sizes a single-surface test never reaches: a flip
/// phone cover panel, a small phone at the largest system text setting, a
/// tablet in landscape, and a live resize that stands in for a rotation or a
/// fold opening with the screen already built.
void main() {
  testWidgets('the bar never crowds out the stage on a small cover screen', (tester) async {
    await pumpTraceScreen(tester, surface: const Size(280, 480));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);

    final screen = tester.getRect(find.byType(Scaffold));
    final stage = tester.getRect(find.byType(TraceStage));
    final controls = tester.getRect(find.byType(TraceControls));

    expect(stage.height, greaterThan(0));
    expect(controls.bottom, lessThanOrEqualTo(screen.bottom));
    // The bar is chrome under the picture, so it must not take half the phone.
    expect(controls.height, lessThan(screen.height * 0.5));
    // And every control is still on the screen, not merely built.
    expect(screen.contains(tester.getRect(find.byKey(traceOpacitySliderKey)).center), isTrue);
  });

  testWidgets('the largest system text setting wraps instead of clipping', (tester) async {
    // 3.0 is the top of the Accessibility settings range on Android, and the
    // narrow surface is a flip phone's cover panel.
    await pumpTraceScreen(tester, surface: const Size(280, 640), textScale: 3);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);

    final screen = tester.getRect(find.byType(Scaffold));
    for (final key in [traceLockToggleKey, traceGridToggleKey, traceOpacitySliderKey]) {
      expect(screen.contains(tester.getRect(find.byKey(key)).center), isTrue);
    }
    expect(tester.getRect(find.byType(TraceControls)).bottom, lessThanOrEqualTo(screen.bottom));
  });

  testWidgets('a tablet in landscape gets one row and a large stage', (tester) async {
    await pumpTraceScreen(tester, surface: const Size(1280, 800));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);

    final slider = tester.getRect(find.byKey(traceOpacitySliderKey));
    final grid = tester.getRect(find.byKey(traceGridToggleKey));
    expect(slider.left, greaterThan(grid.right));
    expect(slider.top, lessThan(grid.bottom));

    final stage = tester.getRect(find.byType(TraceStage));
    final controls = tester.getRect(find.byType(TraceControls));
    // A single compact row, so the picture keeps the height on a short screen.
    expect(controls.height, lessThan(stage.height * 0.25));
  });

  testWidgets('a live resize re-lays the bar out without rebuilding the state', (tester) async {
    final ref = await pumpTraceScreen(
      tester,
      surface: const Size(360, 720),
      guide: stageGuide,
    );
    await tester.pumpAndSettle();

    // Stacked on the phone.
    final narrowGrid = tester.getRect(find.byKey(traceGridToggleKey));
    final narrowSlider = tester.getRect(find.byKey(traceOpacitySliderKey));
    expect(narrowSlider.top, greaterThanOrEqualTo(narrowGrid.bottom));

    // A setting set before the resize has to survive it.
    await tester.tap(find.byKey(traceGridToggleKey));
    await tester.pumpAndSettle();

    // A fold opening or a rotation, with the screen already on screen. Nothing
    // here remounts the widget tree, so a size cached from the first build
    // would keep the stacked arrangement.
    tester.view.physicalSize = const Size(1000, 720);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);

    final wideGrid = tester.getRect(find.byKey(traceGridToggleKey));
    final wideSlider = tester.getRect(find.byKey(traceOpacitySliderKey));
    expect(wideSlider.left, greaterThan(wideGrid.right));

    // The session is untouched by the layout change: the stage still fills the
    // space left over and the paper still fits inside it.
    final screen = tester.getRect(find.byType(Scaffold));
    final stage = tester.getRect(find.byType(TraceStage));
    final paper = tester.getRect(find.byType(AspectRatio));
    expect(stage.width, closeTo(screen.width, 1));
    expect(stage.contains(paper.topLeft), isTrue);
    expect(stage.contains(paper.bottomRight - const Offset(1, 1)), isTrue);

    final session = ref.read(traceSessionProvider);
    expect(session.showGrid, isTrue);
    expect(session.opacity, TraceSessionState.defaultOpacity);
    expect(session.locked, isFalse);
  });
}
