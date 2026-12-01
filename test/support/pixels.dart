import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

/// Red channel of the pixel under [point] in the layer captured by
/// [boundaryKey], read from what was rendered so a test can judge the value a
/// token produces instead of a copy of the token or of the widget tree that
/// painted it.
Future<int> renderedRedAt(WidgetTester tester, Key boundaryKey, Offset point) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(boundaryKey));
  final red = await tester.runAsync(() async {
    final image = await boundary.toImage();
    final width = image.width;
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    image.dispose();
    return data!.getUint8((point.dy.floor() * width + point.dx.floor()) * 4);
  });
  return red!;
}
