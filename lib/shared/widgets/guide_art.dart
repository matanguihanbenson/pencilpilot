import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../core/models/guide_source.dart';

/// Paints a guide: the converted photo, or one of the built-in abstractions
/// drawn from the space it is given. One widget serves the trace stage, the
/// library tile and the studio preview, so the same guide looks the same
/// everywhere.
class GuideArt extends StatelessWidget {
  const GuideArt({super.key, required this.guide});

  /// The widest a guide is ever decoded at: the same cap the conversion bakes
  /// into an outline, so a phone photo never sits in memory at camera size.
  static const maxDecodeWidth = 1100;

  final GuideSource guide;

  @override
  Widget build(BuildContext context) {
    final bytes = guide.imageBytes;
    if (bytes == null) {
      return CustomPaint(
        painter: GuideMotifPainter(motif: guide.motif ?? GuideMotif.rings),
        child: const SizedBox.expand(),
      );
    }

    // A photo is decoded at the space it is drawn, not at camera size: a tile
    // draws it small, a phone stage draws it nearly full width, and the cap of
    // 1100 px stops a large photo from decoding huge anywhere.
    final pixelRatio = MediaQuery.devicePixelRatioOf(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final int? cacheWidth = width.isFinite
            ? (width * pixelRatio).round().clamp(1, maxDecodeWidth).toInt()
            : null;

        return Image.memory(
          bytes,
          cacheWidth: cacheWidth,
          fit: BoxFit.contain,
          gaplessPlayback: true,
          filterQuality: FilterQuality.medium,
        );
      },
    );
  }
}

/// The built-in shapes, as fractions of the paint size. Nothing is scaled from a
/// fixed pixel count, so a tile and a full stage draw the same figure.
class GuideMotifPainter extends CustomPainter {
  const GuideMotifPainter({required this.motif, this.color = AppColors.ink});

  final GuideMotif motif;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = (size.shortestSide * 0.02).clamp(1.5, 6.0);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final w = size.width;
    final h = size.height;

    switch (motif) {
      case GuideMotif.rings:
        final centre = Offset(w * 0.5, h * 0.55);
        canvas.drawCircle(centre, size.shortestSide * 0.3, paint);
        canvas.drawCircle(centre, size.shortestSide * 0.19, paint);
        canvas.drawCircle(Offset(w * 0.5, h * 0.22), size.shortestSide * 0.09, paint);
      case GuideMotif.leaf:
        final leaf = Path()
          ..moveTo(w * 0.5, h * 0.2)
          ..cubicTo(w * 0.86, h * 0.4, w * 0.8, h * 0.72, w * 0.5, h * 0.8)
          ..cubicTo(w * 0.2, h * 0.72, w * 0.14, h * 0.4, w * 0.5, h * 0.2);
        canvas.drawPath(leaf, paint);
        canvas.drawLine(Offset(w * 0.5, h * 0.8), Offset(w * 0.5, h * 0.92), paint);
        canvas.drawLine(Offset(w * 0.5, h * 0.42), Offset(w * 0.5, h * 0.7), paint);
      case GuideMotif.vase:
        final vase = Path()
          ..moveTo(w * 0.41, h * 0.22)
          ..lineTo(w * 0.59, h * 0.22)
          ..lineTo(w * 0.59, h * 0.38)
          ..cubicTo(w * 0.82, h * 0.52, w * 0.72, h * 0.82, w * 0.5, h * 0.82)
          ..cubicTo(w * 0.28, h * 0.82, w * 0.18, h * 0.52, w * 0.41, h * 0.38)
          ..close();
        canvas.drawPath(vase, paint);
      case GuideMotif.arch:
        final arch = Path()
          ..moveTo(w * 0.24, h * 0.82)
          ..lineTo(w * 0.24, h * 0.44)
          ..quadraticBezierTo(w * 0.5, h * 0.14, w * 0.76, h * 0.44)
          ..lineTo(w * 0.76, h * 0.82);
        canvas.drawPath(arch, paint);
    }
  }

  @override
  bool shouldRepaint(GuideMotifPainter oldDelegate) =>
      oldDelegate.motif != motif || oldDelegate.color != color;
}
