import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/errors/app_failure.dart';
import '../state/trace_session_controller.dart';
import '../state/trace_session_state.dart';

const traceFlatBackdropKey = ValueKey('trace-flat-backdrop');
const traceCameraNoticeKey = ValueKey('trace-camera-notice');

/// The trace stage's backdrop: the live camera preview once it runs, and the
/// flat charcoal surface the stage has always had everywhere a camera cannot
/// start (web, an emulator, a desktop build, a denied permission), so the
/// overlay and controls keep working either way (D-040, D-050).
///
/// Which one to paint comes from the session's `preview` status, not from a
/// widget's own flag, so a camera failure cannot leave the stage half switched.
class TraceBackdrop extends ConsumerWidget {
  const TraceBackdrop({super.key, required this.liveView});

  /// The preview handed over by the camera session, null when none runs.
  final Widget? liveView;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(traceSessionProvider);
    final view = liveView;
    if (view != null && session.preview == TracePreviewStatus.ready) return view;

    final failure = session.cameraFailure;
    return ColoredBox(
      key: traceFlatBackdropKey,
      color: AppColors.charcoalRaised,
      child: failure == null ? const SizedBox.shrink() : _CameraNotice(failure: failure),
    );
  }
}

/// What the user is told when the preview does not start. The copy comes from
/// the error catalogue (rules.md section 7), and the code is shown so a report
/// can name the exact failure.
class _CameraNotice extends StatelessWidget {
  const _CameraNotice({required this.failure});

  final AppFailure failure;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final statement = failure.definition;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: FractionallySizedBox(
          widthFactor: 0.86,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                statement.title,
                style: theme.textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                statement.whatHappened,
                style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.paperDim),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                failure.code.code,
                key: traceCameraNoticeKey,
                style: theme.textTheme.labelSmall?.copyWith(color: AppColors.paperDim),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
