import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pencilpilot/app/theme/app_colors.dart';
import 'package:pencilpilot/features/trace/widgets/trace_grid.dart';

import '../../support/pixels.dart';

const gridBoundaryKey = ValueKey('grid-boundary');
const gridSize = Size(400, 400);

/// Boots the grid on its own over black, so a guide pixel is paper at the guide
/// alpha and nothing else.
Future<void> pumpGrid(WidgetTester tester) async {
  await tester.pumpWidget(
    RepaintBoundary(
      key: gridBoundaryKey,
      child: SizedBox.fromSize(
        size: gridSize,
        child: const ColoredBox(color: Colors.black, child: TraceGrid()),
      ),
    ),
  );
}

void main() {
  // The guard the card tokens have: the rendered widget is compared with what
  // the token says it should look like, so a literal in the painter that drifts
  // from the token fails here even though it would still draw a line.
  testWidgets('draws paper at the guide alpha, taken from the token', (tester) async {
    await pumpGrid(tester);

    final guideX = gridSize.width * thirdsGuideFractions[1];
    // A one-pixel line splits its coverage across the two columns it crosses, so
    // the pair's red adds up to paper at the token alpha however the paint
    // engine splits it, which makes the expected value exact rather than a band.
    final red = await renderedRedAt(tester, gridBoundaryKey, Offset(guideX, 100)) +
        await renderedRedAt(tester, gridBoundaryKey, Offset(guideX + 1, 100));

    // Paper's own red channel, so the guard follows the palette as well as the
    // alpha instead of repeating the channel as a literal.
    expect(red, closeTo(AppColors.paper.r * 255 * AppOpacities.guideLine, 3));
  });
}
