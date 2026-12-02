import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pencilpilot/core/errors/app_error_code.dart';
import 'package:pencilpilot/core/errors/app_failure.dart';
import 'package:pencilpilot/features/trace/camera/camera_port.dart';
import 'package:pencilpilot/features/trace/camera/trace_camera_session.dart';
import 'package:pencilpilot/features/trace/state/trace_session_controller.dart';
import 'package:pencilpilot/features/trace/state/trace_session_state.dart';

import '../../../support/fake_camera_port.dart';
import '../../../support/ref_probe.dart';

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
  testWidgets('a started preview reports ready and hands over its view', (tester) async {
    final ref = await _pumpScope(tester);
    final port = FakeCameraPort(cameraPresent: true);
    final session = TraceCameraSession(
      port: port,
      controller: ref.read(traceSessionProvider.notifier),
    );

    expect(session.isRunning, isFalse);

    await session.start();

    expect(session.isRunning, isTrue);
    expect(session.liveView, isNotNull);
    expect(ref.read(traceSessionProvider).preview, TracePreviewStatus.ready);
    expect(ref.read(traceSessionProvider).cameraFailure, isNull);

    // Starting twice never opens a second sensor, so a rebuild cannot stack
    // cameras on top of each other.
    await session.start();
    expect(port.startCount, 1);
  });

  testWidgets('a denied permission reaches the session as its own code', (tester) async {
    final ref = await _pumpScope(tester);
    final session = TraceCameraSession(
      port: FakeCameraPort(
        cameraPresent: true,
        startFailure: const AppFailure(AppErrorCode.cameraPermissionDenied),
      ),
      controller: ref.read(traceSessionProvider.notifier),
    );

    await tester.runAsync(session.start);

    final state = ref.read(traceSessionProvider);
    expect(state.preview, TracePreviewStatus.unavailable);
    expect(state.cameraFailure?.code, AppErrorCode.cameraPermissionDenied);
    expect(session.liveView, isNull);
  });

  testWidgets('an unexpected start error becomes an unavailable camera', (tester) async {
    final ref = await _pumpScope(tester);
    final session = TraceCameraSession(
      port: _ThrowingPort(),
      controller: ref.read(traceSessionProvider.notifier),
    );

    await tester.runAsync(session.start);

    final state = ref.read(traceSessionProvider);
    expect(state.preview, TracePreviewStatus.unavailable);
    expect(state.cameraFailure?.code, AppErrorCode.cameraUnavailable);
    expect(state.cameraFailure?.cause, isA<StateError>());
  });

  testWidgets('a target without a camera reports the coded unavailable failure', (tester) async {
    final ref = await _pumpScope(tester);
    final session = TraceCameraSession(
      port: FakeCameraPort(),
      controller: ref.read(traceSessionProvider.notifier),
    );

    expect(await tester.runAsync(session.hasCamera), isFalse);
    session.reportUnavailable();

    expect(ref.read(traceSessionProvider).cameraFailure?.code, AppErrorCode.cameraUnavailable);
  });

  testWidgets('declining the explanation reports a denial without asking', (tester) async {
    final ref = await _pumpScope(tester);
    final port = FakeCameraPort(cameraPresent: true);
    final session = TraceCameraSession(
      port: port,
      controller: ref.read(traceSessionProvider.notifier),
    );

    session.reportPermissionDeclined();

    expect(port.startCount, 0);
    expect(ref.read(traceSessionProvider).cameraFailure?.code, AppErrorCode.cameraPermissionDenied);
  });

  testWidgets('stopping releases the handle and lets a later start run again', (tester) async {
    final ref = await _pumpScope(tester);
    final port = FakeCameraPort(cameraPresent: true);
    final session = TraceCameraSession(
      port: port,
      controller: ref.read(traceSessionProvider.notifier),
    );

    await tester.runAsync(session.start);
    await tester.runAsync(session.stop);

    expect(port.releaseCount, 1);
    expect(session.isRunning, isFalse);
    expect(session.liveView, isNull);

    await tester.runAsync(session.start);
    expect(port.startCount, 2);
    expect(session.isRunning, isTrue);
  });

  testWidgets('the preview status starts at starting', (tester) async {
    final ref = await _pumpScope(tester);
    expect(ref.read(traceSessionProvider).preview, TracePreviewStatus.starting);
    expect(ref.read(traceSessionProvider).cameraFailure, isNull);
  });
}

/// A port whose plugin call fails in a way the adapter must still turn into a
/// coded failure rather than letting an exception escape.
class _ThrowingPort extends FakeCameraPort {
  _ThrowingPort() : super(cameraPresent: true);

  @override
  Future<CameraPreviewHandle> start() async => throw StateError('plugin call failed');
}
