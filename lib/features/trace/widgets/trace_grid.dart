import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';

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
      ..color = AppColors.paper.withValues(alpha: 0.32)
      ..strokeWidth = 1;

    for (var i = 1; i <= 2; i++) {
      final dx = size.width * i / 3;
      canvas.drawLine(Offset(dx, 0), Offset(dx, size.height), line);
      final dy = size.height * i / 3;
      canvas.drawLine(Offset(0, dy), Offset(size.width, dy), line);
    }
  }

  @override
  bool shouldRepaint(_ThirdsGridPainter oldDelegate) => false;
}
