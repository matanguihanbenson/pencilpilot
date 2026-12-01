import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pencilpilot/app/theme/app_colors.dart';
import 'package:pencilpilot/app/theme/app_theme.dart';
import 'package:pencilpilot/features/trace/state/trace_session_controller.dart';
import 'package:pencilpilot/features/trace/state/trace_session_state.dart';
import 'package:pencilpilot/features/trace/trace_screen.dart';
import 'package:pencilpilot/features/trace/widgets/trace_controls.dart';
import 'package:pencilpilot/features/trace/widgets/trace_gesture_layer.dart';
import 'package:pencilpilot/features/trace/widgets/trace_grid.dart';
import 'package:pencilpilot/features/trace/widgets/trace_overlay.dart';
import 'package:pencilpilot/features/trace/widgets/trace_stage.dart';

import '../../support/ref_probe.dart';

/// Boots the real screen so every assertion is about a tap on the real control
/// reaching the one owner of the session, not about a widget's own copy of it.
///
/// The surface is a parameter because the bar is supposed to arrange itself for
/// the space it is given: a test that always ran at one size would prove the
/// layout at that size and nothing about a phone, a tablet or a large text
/// setting. Drawn at a device pixel ratio of one, so a surface size in the test
/// is the same number in logical pixels.
Future<WidgetRef> pumpTraceScreen(
  WidgetTester tester, {
  Size surface = const Size(800, 600),
  double textScale = 1,
}) async {
  tester.view.physicalSize = surface;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  WidgetRef? captured;

  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        theme: AppTheme.charcoal(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: Stack(
          children: [
            const TraceScreen(),
            RefProbe(onRef: (ref) => captured = ref),
          ],
        ),
      ),
    ),
  );

  return captured!;
}

void main() {
  testWidgets('the lock control locks the outline and takes the gestures away', (tester) async {
    final ref = await pumpTraceScreen(tester);

    await tester.tap(find.byKey(traceLockToggleKey));
    await tester.pumpAndSettle();

    expect(ref.read(traceSessionProvider).locked, isTrue);
    expect(
      find.descendant(of: find.byType(TraceGestureLayer), matching: find.byType(GestureDetector)),
      findsNothing,
    );

    await tester.tap(find.byKey(traceLockToggleKey));
    await tester.pumpAndSettle();

    expect(ref.read(traceSessionProvider).locked, isFalse);
    expect(
      find.descendant(of: find.byType(TraceGestureLayer), matching: find.byType(GestureDetector)),
      findsOneWidget,
    );
  });

  testWidgets('the grid control adds and removes the thirds grid', (tester) async {
    await pumpTraceScreen(tester);
    expect(find.byType(TraceGrid), findsNothing);

    await tester.tap(find.byKey(traceGridToggleKey));
    await tester.pumpAndSettle();
    expect(find.byType(TraceGrid), findsOneWidget);

    await tester.tap(find.byKey(traceGridToggleKey));
    await tester.pumpAndSettle();
    expect(find.byType(TraceGrid), findsNothing);
  });

  testWidgets('the opacity control drives the overlay within the working range', (tester) async {
    final ref = await pumpTraceScreen(tester);

    Opacity renderedOpacity() => tester.widget<Opacity>(
          find.descendant(of: find.byType(TraceOverlay), matching: find.byType(Opacity)),
        );

    expect(renderedOpacity().opacity, TraceSessionState.defaultOpacity);

    await tester.drag(find.byKey(traceOpacitySliderKey), const Offset(1000, 0));
    await tester.pumpAndSettle();

    expect(ref.read(traceSessionProvider).opacity, TraceSessionState.maxOpacity);
    expect(renderedOpacity().opacity, TraceSessionState.maxOpacity);
    expect(find.text('100%'), findsOneWidget);

    await tester.drag(find.byKey(traceOpacitySliderKey), const Offset(-2000, 0));
    await tester.pumpAndSettle();

    // The slider cannot leave the range the state clamps to, so the guide can
    // never be faded to nothing or made more solid than a real reference.
    expect(ref.read(traceSessionProvider).opacity, TraceSessionState.minOpacity);
    expect(renderedOpacity().opacity, TraceSessionState.minOpacity);
    expect(find.text('5%'), findsOneWidget);
  });

  testWidgets('a locked session still allows the grid and the opacity', (tester) async {
    final ref = await pumpTraceScreen(tester);

    await tester.tap(find.byKey(traceLockToggleKey));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(traceGridToggleKey));
    await tester.pumpAndSettle();
    await tester.drag(find.byKey(traceOpacitySliderKey), const Offset(1000, 0));
    await tester.pumpAndSettle();

    final session = ref.read(traceSessionProvider);
    expect(session.showGrid, isTrue);
    expect(session.opacity, greaterThan(TraceSessionState.defaultOpacity));
  });

  testWidgets('the controls sit below the stage instead of covering it', (tester) async {
    await pumpTraceScreen(tester);

    final stage = tester.getRect(find.byType(TraceStage));
    final controls = tester.getRect(find.byType(TraceControls));

    expect(stage.bottom, lessThanOrEqualTo(controls.top));
    expect(controls.bottom, lessThanOrEqualTo(tester.view.physicalSize.height / tester.view.devicePixelRatio));
  });

  group('responsive layout', () {
    testWidgets('goes on one row when the screen is wide enough', (tester) async {
      await pumpTraceScreen(tester, surface: const Size(1000, 800));

      final lock = tester.getRect(find.byKey(traceLockToggleKey));
      final grid = tester.getRect(find.byKey(traceGridToggleKey));
      final slider = tester.getRect(find.byKey(traceOpacitySliderKey));

      // Beside the toggles and on the same band, so the bar is one row tall on
      // a tablet or a landscape phone instead of eating the stage's height.
      expect(slider.left, greaterThan(grid.right));
      expect(slider.top, lessThan(lock.bottom));
    });

    testWidgets('stacks when the screen is narrow', (tester) async {
      await pumpTraceScreen(tester, surface: const Size(360, 700));

      final grid = tester.getRect(find.byKey(traceGridToggleKey));
      final slider = tester.getRect(find.byKey(traceOpacitySliderKey));

      expect(slider.top, greaterThanOrEqualTo(grid.bottom));
    });

    testWidgets('keeps the bar on screen and usable at a large text setting', (tester) async {
      await pumpTraceScreen(tester, surface: const Size(320, 640), textScale: 2);

      expect(tester.takeException(), isNull);
      expect(tester.getRect(find.byType(TraceControls)).bottom, lessThanOrEqualTo(640));

      // Still reachable, not merely drawn.
      await tester.tap(find.byKey(traceGridToggleKey));
      await tester.pumpAndSettle();
      expect(find.byType(TraceGrid), findsOneWidget);
    });

    testWidgets('sizes the stand-in paper from the stage instead of a fixed block', (tester) async {
      await pumpTraceScreen(tester, surface: const Size(400, 700));
      final onPhone = tester.getSize(find.byType(AspectRatio));

      await pumpTraceScreen(tester, surface: const Size(900, 900));
      final onTablet = tester.getSize(find.byType(AspectRatio));

      expect(onPhone.width, greaterThan(0));
      expect(onTablet.width, greaterThan(onPhone.width));
      expect(onPhone.width / onPhone.height, closeTo(AppRatios.standInTemplate, 0.01));
      expect(onTablet.width / onTablet.height, closeTo(AppRatios.standInTemplate, 0.01));

      // It stays inside the stage it was measured from, on both surfaces.
      final stage = tester.getRect(find.byType(TraceStage));
      final paper = tester.getRect(find.byType(AspectRatio));
      expect(stage.contains(paper.topLeft), isTrue);
      expect(stage.contains(paper.bottomRight - const Offset(1, 1)), isTrue);
    });
  });
}
