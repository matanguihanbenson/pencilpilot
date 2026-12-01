import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import 'widgets/trace_controls.dart';
import 'widgets/trace_stage.dart';

/// The trace route's screen. The camera half of Phase 1 is blocked on a device
/// (D-034), so the stage runs over a flat surface and a plain paper block: the
/// backdrop and the template are already stage parameters (D-040), so the
/// preview and real template content drop in here without touching the overlay.
///
/// The controls sit under the stage rather than floating over it, so no part of
/// the traced picture is hidden behind a bar while a finger is on the phone.
///
/// Nothing here carries a size of its own: the stage takes every pixel the bar
/// does not need and the paper block is a ratio of that space, so the screen
/// holds on a small phone, a tablet, a foldable cover screen and a landscape
/// phone alike (D-047).
class TraceScreen extends StatelessWidget {
  const TraceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // One ellipsized line, so a large system text setting shortens the
        // title instead of clipping it mid-glyph.
        title: const Text('Trace Session', maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      body: const Column(
        children: [
          Expanded(
            child: TraceStage(
              backdrop: ColoredBox(color: AppColors.charcoalRaised),
              template: FractionallySizedBox(
                widthFactor: AppRatios.standInTemplateInset,
                heightFactor: AppRatios.standInTemplateInset,
                child: Center(
                  // A ratio, not a footprint: the sheet keeps its shape and
                  // takes its size from the stage, so no phone or tablet shows
                  // the same fixed block.
                  child: AspectRatio(
                    aspectRatio: AppRatios.standInTemplate,
                    child: ColoredBox(color: AppColors.paper),
                  ),
                ),
              ),
            ),
          ),
          TraceControls(),
        ],
      ),
    );
  }
}
