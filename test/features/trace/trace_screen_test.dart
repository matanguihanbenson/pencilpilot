import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pencilpilot/app/app.dart';
import 'package:pencilpilot/app/router.dart';
import 'package:pencilpilot/core/errors/app_error_code.dart';
import 'package:pencilpilot/core/errors/app_failure.dart';
import 'package:pencilpilot/features/trace/camera/camera_port.dart';
import 'package:pencilpilot/features/trace/state/trace_session_controller.dart';
import 'package:pencilpilot/features/trace/state/trace_session_state.dart';
import 'package:pencilpilot/features/trace/widgets/trace_backdrop.dart';
import 'package:pencilpilot/features/trace/widgets/trace_controls.dart';
import 'package:pencilpilot/features/trace/widgets/trace_gesture_layer.dart';
import 'package:pencilpilot/features/trace/widgets/trace_grid.dart';
import 'package:pencilpilot/features/trace/widgets/trace_stage.dart';

import '../../support/fake_camera_port.dart';
import '../../support/trace_screen_harness.dart';

/// The sentence the pre-permission explanation reuses from the catalogue.
final permissionExplanation =
    AppErrorCode.cameraPermissionDenied.definition.whatHappened;

void main() {
  // Walks the real navigation path, because the route table is the only place
  // the screen is named and a placeholder left in that table still opens.
  testWidgets('the trace route renders the stage', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: PencilPilotApp()));

    tester.state<NavigatorState>(find.byType(Navigator).first).pushNamed(AppRoutes.traceSession);
    await tester.pumpAndSettle();

    expect(find.byType(TraceStage), findsOneWidget);
    expect(find.text('Trace Session'), findsOneWidget);
  });

  group('camera preview', () {
    testWidgets('a target with no camera keeps the flat backdrop', (tester) async {
      final port = FakeCameraPort();
      await pumpTraceScreen(tester, port: port);
      await tester.pumpAndSettle();

      expect(port.startCount, 0);
      expect(find.byKey(traceFlatBackdropKey), findsOneWidget);
      expect(find.byKey(fakeCameraPreviewKey), findsNothing);
      // The failure is coded and named, never generic text.
      expect(find.text(AppErrorCode.cameraUnavailable.code), findsOneWidget);
      // And the screen still works: the overlay and the bar are both there.
      expect(find.byType(TraceGestureLayer), findsOneWidget);
      expect(find.byType(TraceControls), findsOneWidget);
    });

    testWidgets('the explanation comes before the ask, and declining asks nothing', (tester) async {
      final port = FakeCameraPort(cameraPresent: true);
      await pumpTraceScreen(tester, port: port);
      await tester.pumpAndSettle();

      expect(find.text(permissionExplanation), findsOneWidget);
      expect(port.startCount, 0);

      await tester.tap(find.text('Not now'));
      await tester.pumpAndSettle();

      expect(port.startCount, 0);
      expect(find.byKey(traceFlatBackdropKey), findsOneWidget);
      expect(find.text(AppErrorCode.cameraPermissionDenied.code), findsOneWidget);
    });

    testWidgets('a denied permission falls back to the flat backdrop', (tester) async {
      final port = FakeCameraPort(
        cameraPresent: true,
        startFailure: const AppFailure(AppErrorCode.cameraPermissionDenied),
      );
      await pumpTraceScreen(tester, port: port);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      expect(port.startCount, 1);
      expect(find.byKey(traceFlatBackdropKey), findsOneWidget);
      expect(find.byKey(fakeCameraPreviewKey), findsNothing);
      expect(find.text(AppErrorCode.cameraPermissionDenied.code), findsOneWidget);
    });

    testWidgets('an allowed camera puts the live preview under a working overlay', (tester) async {
      final port = FakeCameraPort(cameraPresent: true);
      final ref = await pumpTraceScreen(tester, port: port, guide: stageGuide);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      expect(port.startCount, 1);
      expect(ref.read(traceSessionProvider).preview, TracePreviewStatus.ready);
      expect(find.byKey(fakeCameraPreviewKey), findsOneWidget);
      expect(find.byKey(traceFlatBackdropKey), findsNothing);

      // The overlay still takes gestures over the preview.
      await tester.drag(find.byType(TraceStage), const Offset(40, 0));
      await tester.pumpAndSettle();
      expect(ref.read(traceSessionProvider).offset.dx, greaterThan(0));

      // Lock takes the gestures away, exactly as it does over the stand-in.
      await tester.tap(find.byKey(traceLockToggleKey));
      await tester.pumpAndSettle();
      expect(ref.read(traceSessionProvider).locked, isTrue);
      expect(
        find.descendant(of: find.byType(TraceGestureLayer), matching: find.byType(GestureDetector)),
        findsNothing,
      );

      // Grid and opacity stay available while locked, over the live preview.
      await tester.tap(find.byKey(traceGridToggleKey));
      await tester.pumpAndSettle();
      expect(find.byType(TraceGrid), findsOneWidget);

      await tester.drag(find.byKey(traceOpacitySliderKey), const Offset(1000, 0));
      await tester.pumpAndSettle();
      expect(ref.read(traceSessionProvider).opacity, TraceSessionState.maxOpacity);

      expect(find.byKey(fakeCameraPreviewKey), findsOneWidget);
    });

    testWidgets('a camera already granted starts with no explanation at all', (tester) async {
      final port = FakeCameraPort(cameraPresent: true, access: CameraAccess.granted);
      final ref = await pumpTraceScreen(tester, port: port, guide: stageGuide);
      await tester.pumpAndSettle();

      expect(find.text('Continue'), findsNothing);
      expect(find.text('Not now'), findsNothing);
      expect(port.startCount, 1);
      expect(ref.read(traceSessionProvider).preview, TracePreviewStatus.ready);
      expect(find.byKey(fakeCameraPreviewKey), findsOneWidget);
    });

    testWidgets('a granted camera stays silent on every later visit', (tester) async {
      final port = FakeCameraPort(cameraPresent: true, access: CameraAccess.granted);
      await pumpTraceScreen(tester, port: port, guide: stageGuide);
      await tester.pumpAndSettle();

      // Close the screen and open it again, which is what a second tap on Start
      // tracing does: the dialog must not come back.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await pumpTraceScreen(tester, port: port, guide: stageGuide);
      await tester.pumpAndSettle();

      expect(find.text('Continue'), findsNothing);
      expect(port.startCount, 2);
    });

    testWidgets('a blocked camera offers settings instead of a prompt that cannot appear', (tester) async {
      final port = FakeCameraPort(cameraPresent: true, access: CameraAccess.blocked);
      await pumpTraceScreen(tester, port: port, guide: stageGuide);
      await tester.pumpAndSettle();

      expect(find.text('Continue'), findsNothing);
      await tester.tap(find.text('Open settings'));
      await tester.pumpAndSettle();

      expect(port.settingsCount, 1);
      expect(port.startCount, 0);
      expect(find.byKey(traceFlatBackdropKey), findsOneWidget);
    });

    testWidgets('a started preview is released when the screen closes', (tester) async {
      final port = FakeCameraPort(cameraPresent: true);
      await pumpTraceScreen(tester, port: port);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      // Replacing the screen disposes it, which hands the sensor back instead of
      // leaving it open behind the next route.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();

      expect(port.releaseCount, 1);
    });
  });
}
