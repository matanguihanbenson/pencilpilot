import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/trace_session_controller.dart';

/// Turns a scale gesture into session updates. It holds no state of its own: the
/// two accumulators below only convert the gesture's cumulative scale and
/// rotation into the per-update deltas the controller expects, so the session
/// remains the single owner of the transform.
///
/// While the overlay is locked the detector is not built at all, which is what
/// makes the lock absolute rather than a filter that gestures are checked
/// against after the fact.
class TraceGestureLayer extends ConsumerStatefulWidget {
  const TraceGestureLayer({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<TraceGestureLayer> createState() => _TraceGestureLayerState();
}

class _TraceGestureLayerState extends ConsumerState<TraceGestureLayer> {
  double _lastScale = 1;
  double _lastRotation = 0;

  @override
  Widget build(BuildContext context) {
    final locked = ref.watch(traceSessionProvider.select((session) => session.locked));
    if (locked) return widget.child;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onDoubleTap: () => ref.read(traceSessionProvider.notifier).reset(),
      onScaleStart: (_) {
        _lastScale = 1;
        _lastRotation = 0;
      },
      onScaleUpdate: (details) {
        ref.read(traceSessionProvider.notifier).applyGesture(
              panDelta: details.focalPointDelta,
              scaleFactor: details.scale / _lastScale,
              rotationDelta: details.rotation - _lastRotation,
            );
        _lastScale = details.scale;
        _lastRotation = details.rotation;
      },
      child: widget.child,
    );
  }
}
