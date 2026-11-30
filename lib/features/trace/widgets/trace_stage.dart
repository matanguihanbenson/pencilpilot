import 'package:flutter/material.dart';

import 'trace_gesture_layer.dart';
import 'trace_overlay.dart';

/// The trace screen's content area: a backdrop with the interactive overlay on
/// top, clipped to the stage. The backdrop is a parameter rather than a camera,
/// so the same widget runs over a stand-in in tests and over the preview once
/// the device half of the phase lands.
class TraceStage extends StatelessWidget {
  const TraceStage({super.key, required this.backdrop, required this.template});

  final Widget backdrop;
  final Widget template;

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: Stack(
        fit: StackFit.expand,
        children: [
          backdrop,
          TraceGestureLayer(child: TraceOverlay(template: template)),
        ],
      ),
    );
  }
}
