import 'package:flutter/widgets.dart';

/// The only code allowed to talk to a camera plugin (D-035). The trace feature
/// depends on this interface, so the screen can be driven by a fake port in
/// tests and by a flat backdrop wherever a camera cannot start.
///
/// The adapter reports outcomes to `TraceSessionController`, never by setting
/// overlay state itself, and it never hands the plugin object to a widget: a
/// widget only ever paints [CameraPreviewHandle.view].
abstract interface class CameraPort {
  /// Whether this device and build expose a camera at all. False where the
  /// platform has no implementation or no sensor is reported, which keeps an
  /// unsupported target on the flat backdrop instead of asking for nothing.
  Future<bool> hasCamera();

  /// Starts the sensor and returns the preview. Throws an `AppFailure` with a
  /// catalogue code when permission is denied or the camera cannot start.
  Future<CameraPreviewHandle> start();

  /// Releases the sensor. Safe to call when nothing started.
  Future<void> stop();
}

/// A started camera: the widget that paints its frames and the release hook
/// that owns the plugin object.
abstract interface class CameraPreviewHandle {
  Widget get view;

  Future<void> release();
}
