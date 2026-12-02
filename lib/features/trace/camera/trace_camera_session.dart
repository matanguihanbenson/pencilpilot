import 'package:flutter/widgets.dart';

import '../../../core/errors/app_error_code.dart';
import '../../../core/errors/app_failure.dart';
import '../state/trace_session_controller.dart';
import 'camera_port.dart';

/// Drives the camera for one trace screen: it owns the port handle and reports
/// every outcome to the session controller, which owns the state the screen
/// renders. This is the adapter half of `TRACE_SESSION_CONTRACT.md`, so the
/// widget never holds a plugin object and the controller never holds hardware.
class TraceCameraSession {
  TraceCameraSession({required this.port, required this.controller});

  final CameraPort port;
  final TraceSessionController controller;

  CameraPreviewHandle? _handle;

  bool get isRunning => _handle != null;

  /// The live preview to paint, or null until a start succeeds.
  Widget? get liveView => _handle?.view;

  Future<bool> hasCamera() => port.hasCamera();

  /// The permission state, without asking: the screen explains only when the
  /// camera is not already allowed (D-065).
  Future<CameraAccess> checkAccess() => port.checkAccess();

  /// Sends the user to the system settings, the only way back from a blocked
  /// camera permission.
  Future<void> openSystemSettings() => port.openSystemSettings();

  /// Starts the preview. Never throws: a failure reaches the controller as a
  /// coded [AppFailure], so the screen can render the flat backdrop instead.
  Future<void> start() async {
    if (_handle != null) return;
    try {
      _handle = await port.start();
      controller.reportPreviewStarted();
    } on AppFailure catch (failure) {
      controller.reportCameraFailure(failure);
    } catch (error) {
      controller.reportCameraFailure(
        AppFailure(AppErrorCode.cameraUnavailable, cause: error, detail: 'camera_start_unexpected'),
      );
    }
  }

  /// Until the camera package has a renderer for every target, the trace screen
  /// still has to work on web, an emulator and a desktop build. The platform
  /// reports no camera there, so the session reports the coded failure and the
  /// stage keeps the flat backdrop it shipped with.
  void reportUnavailable() {
    controller.reportCameraFailure(
      const AppFailure(AppErrorCode.cameraUnavailable, detail: 'no camera on this target'),
    );
  }

  /// The user declined the in-app explanation, so no platform request was made.
  void reportPermissionDeclined() {
    controller.reportCameraFailure(
      const AppFailure(AppErrorCode.cameraPermissionDenied, detail: 'declined before the system prompt'),
    );
  }

  /// Releases the sensor. The screen owns when that happens (dispose, or the app
  /// going to the background), so this call changes no session state.
  Future<void> stop() async {
    final handle = _handle;
    _handle = null;
    await handle?.release();
  }
}
