import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/router.dart';
import '../../app/theme/app_colors.dart';
import '../../core/state/catalog_state.dart';
import '../../core/state/guide_provider.dart';
import '../../shared/toast/toast_queue.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/guide_art.dart';
import 'camera/camera_permission_dialog.dart';
import 'camera/camera_port.dart';
import 'camera/plugin_camera_port.dart';
import 'camera/trace_camera_session.dart';
import 'state/trace_session_controller.dart';
import 'widgets/trace_backdrop.dart';
import 'widgets/trace_controls.dart';
import 'widgets/trace_stage.dart';

/// The trace route's screen. The stage's backdrop is the live camera preview
/// once it runs, and the flat surface it shipped with wherever a camera cannot
/// start (web, an emulator, a desktop build, a denied permission), so the screen
/// still works on every target (D-050).
///
/// The controls sit under the stage rather than floating over it, so no part of
/// the traced picture is hidden behind a bar while a finger is on the phone.
///
/// Nothing here carries a size of its own: the stage takes every pixel the bar
/// does not need and the paper block is a ratio of that space, so the screen
/// holds on a small phone, a tablet, a foldable cover screen and a landscape
/// phone alike (D-047).
///
/// The guide comes from `traceGuideProvider`, set by the outline studio, a
/// lesson or the library before this route opens. With no guide the stage asks
/// for one, so a trace session can never start with nothing to trace (D-063).
class TraceScreen extends ConsumerStatefulWidget {
  const TraceScreen({super.key});

  @override
  ConsumerState<TraceScreen> createState() => _TraceScreenState();
}

const traceSaveKey = ValueKey('trace-save');
const traceChooseOutlineKey = ValueKey('trace-choose-outline');

class _TraceScreenState extends ConsumerState<TraceScreen> with WidgetsBindingObserver {
  TraceCameraSession? _camera;

  /// One explanation per visit at most: the permission is checked first, so a
  /// granted camera never shows the dialog at all (D-065).
  bool _explainedHere = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _camera = TraceCameraSession(
      port: ref.read(cameraPortProvider),
      controller: ref.read(traceSessionProvider.notifier),
    );
    // After the first frame, so the explanation has a navigator to open on and
    // the stage is already painted behind it.
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_startCamera()));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    final camera = _camera;
    _camera = null;
    if (camera != null) unawaited(camera.stop());
    super.dispose();
  }

  /// A camera released while the app is behind another screen (or in another
  /// app) is what keeps the preview alive on the next resume, so the sensor is
  /// handed back on pause and started again on resume.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final camera = _camera;
    if (camera == null) return;
    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
        unawaited(_releaseCamera(camera));
      case AppLifecycleState.resumed:
        unawaited(_startCamera());
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
        break;
    }
  }

  Future<void> _releaseCamera(TraceCameraSession camera) async {
    await camera.stop();
    if (!mounted) return;
    ref.read(traceSessionProvider.notifier).reportPreviewStopped();
  }

  Future<void> _startCamera() async {
    final camera = _camera;
    if (camera == null || camera.isRunning) return;

    if (!await camera.hasCamera()) {
      camera.reportUnavailable();
      return;
    }
    if (!mounted || !identical(_camera, camera)) return;

    // The permission decides whether there is anything to explain. Granted
    // (now or before) starts straight away, so the dialog cannot reappear on
    // every visit or every launch; only a missing permission earns it.
    final access = await camera.checkAccess();
    if (!mounted || !identical(_camera, camera)) return;

    if (access != CameraAccess.granted) {
      if (_explainedHere) {
        camera.reportPermissionDeclined();
        return;
      }
      _explainedHere = true;

      final wantsAccess = await askForCameraAccess(
        context,
        blocked: access == CameraAccess.blocked,
      );
      if (!mounted || !identical(_camera, camera)) return;
      if (!wantsAccess) {
        camera.reportPermissionDeclined();
        return;
      }
      if (access == CameraAccess.blocked) {
        // The system prompt cannot appear again, so settings is the path back.
        await camera.openSystemSettings();
        if (!mounted || !identical(_camera, camera)) return;
        camera.reportPermissionDeclined();
        return;
      }
    }

    await camera.start();
    if (!mounted || !identical(_camera, camera)) return;
    // The preview widget lives with the adapter, so a rebuild is what hands it
    // to the stage; the session state itself drives the fallback.
    setState(() {});
  }

  /// Saves what is on the sheet as a drawing, and offers the undo that every
  /// delete carries (rules.md section 9). The guide is what names it, so a traced
  /// photo and a lesson both produce a titled drawing.
  void _save() {
    final guide = ref.read(traceGuideProvider);
    final drawings = ref.read(drawingsProvider.notifier);
    final drawing = drawings.save(
      title: guide?.title ?? 'Untitled drawing',
      motif: guide?.motif,
    );
    ref.read(toastQueueProvider.notifier).success(
          'Drawing saved',
          actionLabel: 'Undo',
          onAction: () => drawings.softDelete(drawing.id),
        );
  }

  @override
  Widget build(BuildContext context) {
    final guide = ref.watch(traceGuideProvider);

    return Scaffold(
      appBar: AppBar(
        // One ellipsized line, so a large system text setting shortens the
        // title instead of clipping it mid-glyph.
        title: const Text('Trace Session', maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            key: traceSaveKey,
            tooltip: 'Save drawing',
            onPressed: _save,
            icon: const Icon(Icons.save_outlined),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                TraceStage(
                  backdrop: TraceBackdrop(liveView: _camera?.liveView),
                  // With no outline there is nothing to trace yet, so the stage
                  // carries no sheet at all rather than a blank one (D-063).
                  template: guide == null
                      ? const SizedBox.shrink()
                      : FractionallySizedBox(
                          widthFactor: AppRatios.standInTemplateInset,
                          heightFactor: AppRatios.standInTemplateInset,
                          child: Center(
                            // A ratio, not a footprint: the sheet keeps its
                            // shape and takes its size from the stage, so no
                            // phone or tablet shows the same fixed block.
                            child: AspectRatio(
                              aspectRatio: AppRatios.standInTemplate,
                              child: ColoredBox(
                                color: AppColors.paper,
                                child: Padding(
                                  padding: const EdgeInsets.all(AppSpacing.md),
                                  child: GuideArt(guide: guide),
                                ),
                              ),
                            ),
                          ),
                        ),
                ),
                // Above the stage, not inside its transform, so the offer
                // stays still while the preview moves and the scrim keeps it
                // readable over whatever the camera sees.
                if (guide == null)
                  ColoredBox(
                    color: AppColors.charcoalScrim,
                    child: EmptyState(
                      icon: Icons.image_outlined,
                      title: 'No outline yet',
                      message:
                          'Choose a photo and PencilPilot turns its edges into lines you can trace.',
                      action: FilledButton.icon(
                        key: traceChooseOutlineKey,
                        onPressed: () => Navigator.of(context).pushNamed(AppRoutes.outlineStudio),
                        icon: const Icon(Icons.photo_library_outlined),
                        label: const Text('Choose an outline'),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const TraceControls(),
        ],
      ),
    );
  }
}
