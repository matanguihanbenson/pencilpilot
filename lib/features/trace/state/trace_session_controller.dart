import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/logging/app_log.dart';
import '../../../core/state/user_preferences.dart';
import 'trace_session_state.dart';

/// The single owner of overlay state (spec Section 5, DECISIONS.md D-008).
/// Camera-free by design: the session can be driven and tested with no device,
/// and the camera layer only reads this state when the widget arrives.
final traceSessionProvider =
    NotifierProvider<TraceSessionController, TraceSessionState>(TraceSessionController.new);

class TraceSessionController extends Notifier<TraceSessionState> {
  /// A new session starts the way Settings says it should: the saved default
  /// opacity, and the grid already on if the user asked for it. Read once on
  /// build, so a later preference change never moves a running session.
  @override
  TraceSessionState build() {
    final preferences = ref.read(userPreferencesProvider);
    final starting = const TraceSessionState().setOpacity(preferences.defaultOpacity);
    return preferences.startWithGrid ? starting.toggleGrid() : starting;
  }

  void applyGesture({
    Offset panDelta = Offset.zero,
    double scaleFactor = 1,
    double rotationDelta = 0,
  }) {
    state = state.applyGesture(
      panDelta: panDelta,
      scaleFactor: scaleFactor,
      rotationDelta: rotationDelta,
    );
  }

  void panBy(Offset delta) => state = state.panBy(delta);

  void setScale(double value) => state = state.setScale(value);

  void zoomBy(double factor) => state = state.zoomBy(factor);

  void rotateBy(double radians) => state = state.rotateBy(radians);

  void toggleFlip() => state = state.toggleFlip();

  void setOpacity(double value) => state = state.setOpacity(value);

  void toggleGrid() => state = state.toggleGrid();

  void toggleLock() => state = state.toggleLock();

  void reset() => state = state.reset();

  /// Adapter only (see `TRACE_SESSION_CONTRACT.md`): the preview is running, so
  /// the stage paints it and any earlier failure is forgotten.
  void reportPreviewStarted() => state = state.previewStarted();

  /// Adapter only: a coded camera failure, logged here because the state stays
  /// immutable and pure, and the screen still gets the failure through state.
  void reportCameraFailure(AppFailure failure) {
    AppLog.error(failure.code, cause: failure.cause, detail: failure.detail);
    state = state.previewFailed(failure);
  }

  /// Adapter only: the sensor was released, so the stage drops back to the flat
  /// backdrop until a preview starts again.
  void reportPreviewStopped() => state = state.previewStopped();
}
