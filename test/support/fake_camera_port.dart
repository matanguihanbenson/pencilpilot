import 'package:flutter/widgets.dart';
import 'package:pencilpilot/core/errors/app_failure.dart';
import 'package:pencilpilot/features/trace/camera/camera_port.dart';

const fakeCameraPreviewKey = ValueKey('fake-camera-preview');

/// A camera that never touches a platform channel: it records every intent and
/// answers with a marked widget, so the screen and the adapter can be proven
/// with no hardware.
class FakeCameraPort implements CameraPort {
  FakeCameraPort({
    this.cameraPresent = false,
    this.access = CameraAccess.denied,
    this.startFailure,
    this.previewColor = const Color(0xFF224466),
  });

  /// False keeps a test on the flat backdrop without ever asking, which is the
  /// shape of a web, emulator or desktop target.
  bool cameraPresent;

  /// Denied by default, the shape of a first run: the explanation still has a
  /// job. A test that has already been through the ask sets [CameraAccess.granted].
  CameraAccess access;

  /// Thrown from [start] when set, so a denied permission or a busy sensor can
  /// be exercised without a device.
  AppFailure? startFailure;

  final Color previewColor;

  int startCount = 0;
  int stopCount = 0;
  int releaseCount = 0;
  int settingsCount = 0;

  FakeCameraPreviewHandle? handle;

  @override
  Future<bool> hasCamera() async => cameraPresent;

  @override
  Future<CameraAccess> checkAccess() async => access;

  @override
  Future<void> openSystemSettings() async {
    settingsCount += 1;
  }

  @override
  Future<CameraPreviewHandle> start() async {
    startCount += 1;
    final failure = startFailure;
    if (failure != null) throw failure;
    final created = FakeCameraPreviewHandle(
      color: previewColor,
      onRelease: () => releaseCount += 1,
    );
    handle = created;
    return created;
  }

  @override
  Future<void> stop() async {
    stopCount += 1;
  }
}

class FakeCameraPreviewHandle implements CameraPreviewHandle {
  FakeCameraPreviewHandle({required this.color, required this.onRelease});

  final Color color;
  final VoidCallback onRelease;

  @override
  Widget get view => ColoredBox(key: fakeCameraPreviewKey, color: color);

  @override
  Future<void> release() async => onRelease();
}
