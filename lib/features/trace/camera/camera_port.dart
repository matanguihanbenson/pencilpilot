import 'package:flutter/widgets.dart';

/// The only code allowed to talk to a camera plugin (D-035). The trace feature
/// depends on this interface, so the screen can be driven by a fake port in
/// tests and by a flat backdrop wherever a camera cannot start.
///
/// The adapter reports outcomes to `TraceSessionController`, never by setting
/// overlay state itself, and it never hands the plugin object to a widget: a
/// widget only ever paints [CameraPreviewHandle.view].
/// Where the camera permission stands, asked before the explanation rather than
/// after: granted means no explanation is needed at all (D-065).
enum CameraAccess {
  /// Allowed, now or before. The screen starts with no prompt.
  granted,

  /// Never granted, or denied without "don't ask again": the explanation and
  /// the system ask still have a chance.
  denied,

  /// Denied with "don't ask again" or restricted by the platform, so the
  /// system prompt cannot appear and settings is the only way back.
  blocked,
}

abstract interface class CameraPort {
  /// Whether this device and build expose a camera at all. False where the
  /// platform has no implementation or no sensor is reported, which keeps an
  /// unsupported target on the flat backdrop instead of asking for nothing.
  Future<bool> hasCamera();

  /// The current permission state, checked without asking the system.
  Future<CameraAccess> checkAccess();

  /// Starts the sensor and returns the preview. Throws an `AppFailure` with a
  /// catalogue code when permission is denied or the camera cannot start.
  Future<CameraPreviewHandle> start();

  /// Opens the system settings for this app, which is the only way back from
  /// [CameraAccess.blocked].
  Future<void> openSystemSettings();

  /// Releases the sensor. Safe to call when nothing started.
  Future<void> stop();
}

/// A started camera: the widget that paints its frames and the release hook
/// that owns the plugin object.
abstract interface class CameraPreviewHandle {
  Widget get view;

  Future<void> release();
}
