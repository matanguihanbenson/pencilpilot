import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pencilpilot/features/trace/widgets/trace_stage.dart';

import 'ref_probe.dart';

/// The stage fills this box at the top left of the test surface, so every
/// expected rect in the overlay tests is arithmetic from the origin.
const stageSize = Size(400, 400);
const stageCentre = Offset(200, 200);

const templateKey = ValueKey('trace-template');
const backdropKey = ValueKey('trace-backdrop');
const stageBoundaryKey = ValueKey('trace-stage-boundary');

/// Boots a real [TraceStage] over a flat stand-in instead of a camera, so the
/// transform order and gesture path can be proven with no device.
Future<WidgetRef> pumpTraceStage(WidgetTester tester, {Widget? template}) async {
  WidgetRef? captured;

  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        home: Scaffold(
          body: Stack(
            children: [
              // A boundary of its own so a test can read the stage's pixels and
              // judge paint order from the result rather than from the widget tree.
              RepaintBoundary(
                key: stageBoundaryKey,
                child: SizedBox.fromSize(
                  size: stageSize,
                  child: TraceStage(
                    backdrop: const ColoredBox(key: backdropKey, color: Color(0xFF334455)),
                    template: template ??
                        const ColoredBox(
                          key: templateKey,
                          color: Colors.white,
                          child: SizedBox(width: 100, height: 50),
                        ),
                  ),
                ),
              ),
              RefProbe(onRef: (ref) => captured = ref),
            ],
          ),
        ),
      ),
    ),
  );

  return captured!;
}
