import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/trace_session_controller.dart';
import 'trace_grid.dart';

/// Draws the template over whatever is behind it, applying the session's
/// transform. The order is the one the contract fixes: translate, then rotate,
/// then scale, all about the centre, with the horizontal flip folded into the
/// scale matrix. Scaling about a corner instead would drift against the tested
/// arithmetic, so the order is not an implementation detail.
class TraceOverlay extends ConsumerWidget {
  const TraceOverlay({super.key, required this.template});

  final Widget template;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(traceSessionProvider);

    return Stack(
      fit: StackFit.expand,
      children: [
        if (session.showGrid) const TraceGrid(),
        Center(
          child: Transform.translate(
            offset: session.offset,
            child: Transform.rotate(
              angle: session.rotation,
              child: Transform(
                alignment: Alignment.center,
                transform: Matrix4.diagonal3Values(
                  session.flipped ? -session.scale : session.scale,
                  session.scale,
                  1,
                ),
                child: Opacity(opacity: session.opacity, child: template),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
