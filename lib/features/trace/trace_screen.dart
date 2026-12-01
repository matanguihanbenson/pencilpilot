import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import 'widgets/trace_stage.dart';

/// The trace route's screen. The camera half of Phase 1 is blocked on a device
/// (D-034), so the stage runs over a flat surface and a plain paper block: the
/// backdrop and the template are already stage parameters (D-040), so the
/// preview and real template content drop in here without touching the overlay.
class TraceScreen extends StatelessWidget {
  const TraceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Trace Session')),
      body: TraceStage(
        backdrop: const ColoredBox(color: AppColors.charcoalRaised),
        template: ColoredBox(
          color: AppColors.paper,
          child: SizedBox.fromSize(size: AppSizes.standInTemplate),
        ),
      ),
    );
  }
}
