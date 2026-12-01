import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';

/// Where the guides sit along each edge, as a fraction. The painter and the
/// pixel test both read this, so a probe lands on the line the painter draws
/// instead of on a copy of its arithmetic.
const thirdsGuideFractions = [1 / 3, 2 / 3];

/// Thirds guides over the overlay, to help judge proportion. A guide, not a
/// control, so it never takes a pointer.
class TraceGrid extends StatelessWidget {
  const TraceGrid({super.key});

  @override
  Widget build(BuildContext context) {
    return const IgnorePointer(
      child: CustomPaint(painter: _ThirdsGridPainter()),
    );
  }
}

class _ThirdsGridPainter extends CustomPainter {
  const _ThirdsGridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = AppColors.paper.withValues(alpha: AppOpacities.guideLine)
      ..strokeWidth = 1;

    for (final fraction in thirdsGuideFractions) {
      final dx = size.width * fraction;
      canvas.drawLine(Offset(dx, 0), Offset(dx, size.height), line);
      final dy = size.height * fraction;
      canvas.drawLine(Offset(0, dy), Offset(size.width, dy), line);
    }
  }

  @override
  bool shouldRepaint(_ThirdsGridPainter oldDelegate) => false;
}
