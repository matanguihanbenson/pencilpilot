import 'package:camera/camera.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../core/errors/app_error_code.dart';
import '../../../core/errors/app_failure.dart';
import 'camera_port.dart';

/// The one adapter over the camera plugin. Overridden with a fake in tests, so
/// no widget test needs a platform channel (D-035).
final cameraPortProvider = Provider<CameraPort>((ref) => PluginCameraPort());

/// Starts the rear camera for the trace preview. Every plugin error leaves this
/// class as an [AppFailure] with a catalogue code, so the screen never has to
/// translate a plugin string and no generic failure text can reach the user.
class PluginCameraPort implements CameraPort {
  CameraController? _controller;
  List<CameraDescription>? _cachedCameras;

  @override
  Future<bool> hasCamera() async => (await _cameras()).isNotEmpty;

  /// The permission state without asking: a target with no permission API (the
  /// web build, a widget test) answers "denied", which reads as "not asked
  /// yet" rather than as a grant this app cannot verify.
  @override
  Future<CameraAccess> checkAccess() async {
    try {
      final status = await Permission.camera.status;
      if (status.isGranted || status.isLimited || status.isProvisional) {
        return CameraAccess.granted;
      }
      if (status.isPermanentlyDenied || status.isRestricted) {
        return CameraAccess.blocked;
      }
      return CameraAccess.denied;
    } catch (_) {
      return CameraAccess.denied;
    }
  }

  @override
  Future<void> openSystemSettings() => openAppSettings();

  @override
  Future<CameraPreviewHandle> start() async {
    await stop();

    final cameras = await _cameras();
    if (cameras.isEmpty) {
      throw const AppFailure(
        AppErrorCode.cameraUnavailable,
        detail: 'camera_start: platform reported no camera',
      );
    }

    // Tracing is done over paper on a desk, so the rear camera is the frame the
    // user expects; a device with only a front sensor still starts rather than
    // failing outright.
    final description = cameras.firstWhere(
      (camera) => camera.lensDirection == CameraLensDirection.back,
      orElse: () => cameras.first,
    );

    final controller = CameraController(
      description,
      ResolutionPreset.high,
      // The trace screen only needs frames, so it never asks for the microphone.
      enableAudio: false,
    );

    try {
      await controller.initialize();
    } on CameraException catch (error) {
      await controller.dispose();
      throw _failureFrom(error);
    } catch (error) {
      await controller.dispose();
      throw AppFailure(
        AppErrorCode.cameraUnavailable,
        cause: error,
        detail: 'camera_initialize_failed',
      );
    }

    _controller = controller;
    return _PluginPreviewHandle(controller: controller, port: this);
  }

  @override
  Future<void> stop() async {
    final controller = _controller;
    _controller = null;
    await controller?.dispose();
  }

  /// Enumerating cameras is a platform call that throws where the plugin has no
  /// implementation (a desktop build, a widget test), so an empty list is the
  /// answer that keeps the screen on its flat backdrop.
  Future<List<CameraDescription>> _cameras() async {
    final cached = _cachedCameras;
    if (cached != null) return cached;
    try {
      return _cachedCameras = await availableCameras();
    } catch (_) {
      return _cachedCameras = const <CameraDescription>[];
    }
  }

  AppFailure _failureFrom(CameraException error) {
    final code = error.code.toLowerCase();
    final denied = code.contains('denied') ||
        code.contains('permission') ||
        code.contains('restricted') ||
        code.contains('notauthorized');
    return AppFailure(
      denied ? AppErrorCode.cameraPermissionDenied : AppErrorCode.cameraUnavailable,
      cause: error,
      detail: '${error.code}: ${error.description ?? ''}',
    );
  }
}

class _PluginPreviewHandle implements CameraPreviewHandle {
  const _PluginPreviewHandle({required this.controller, required this.port});

  final CameraController controller;
  final PluginCameraPort port;

  @override
  Widget get view => CameraPreview(controller);

  @override
  Future<void> release() => port.stop();
}
