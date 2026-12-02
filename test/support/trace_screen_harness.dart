import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pencilpilot/app/theme/app_theme.dart';
import 'package:pencilpilot/core/models/guide_source.dart';
import 'package:pencilpilot/core/state/guide_provider.dart';
import 'package:pencilpilot/features/trace/camera/plugin_camera_port.dart';
import 'package:pencilpilot/features/trace/trace_screen.dart';

import 'fake_camera_port.dart';
import 'ref_probe.dart';

/// The outline a stage, transform or layout test traces over, so there is a
/// sheet to measure instead of the choose-an-outline offer.
const stageGuide = GuideSource.motif(title: 'House plant', motif: GuideMotif.rings);

/// Boots the real screen so every assertion is about a tap on the real control
/// reaching the one owner of the session, not about a widget's own copy of it.
///
/// The surface is a parameter because the bar is supposed to arrange itself for
/// the space it is given: a test that always ran at one size would prove the
/// layout at that size and nothing about a phone, a tablet or a large text
/// setting. Drawn at a device pixel ratio of one, so a surface size in the test
/// is the same number in logical pixels.
///
/// The camera port is overridden with a fake that reports no camera by default,
/// which is what the screen must do on a target without one. A test that needs
/// the live preview passes its own [port].
///
/// A test about the stage, the transform or the controls loads a [guide] first,
/// because a session with no outline shows the choose-an-outline offer instead of
/// a sheet (D-063).
Future<WidgetRef> pumpTraceScreen(
  WidgetTester tester, {
  Size surface = const Size(800, 600),
  double textScale = 1,
  FakeCameraPort? port,
  GuideSource? guide,
}) async {
  tester.view.physicalSize = surface;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  WidgetRef? captured;
  final cameraPort = port ?? FakeCameraPort();

  await tester.pumpWidget(
    ProviderScope(
      overrides: [cameraPortProvider.overrideWithValue(cameraPort)],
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

  final ref = captured!;
  if (guide != null) {
    ref.read(traceGuideProvider.notifier).show(guide);
    await tester.pumpAndSettle();
  }

  return ref;
}
