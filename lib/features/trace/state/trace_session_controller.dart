import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'trace_session_state.dart';

/// The single owner of overlay state (spec Section 5, DECISIONS.md D-008).
/// Camera-free by design: the session can be driven and tested with no device,
/// and the camera layer only reads this state when the widget arrives.
final traceSessionProvider =
    NotifierProvider<TraceSessionController, TraceSessionState>(TraceSessionController.new);

class TraceSessionController extends Notifier<TraceSessionState> {
  @override
  TraceSessionState build() => const TraceSessionState();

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
}
