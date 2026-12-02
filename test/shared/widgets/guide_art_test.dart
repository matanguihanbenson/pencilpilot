import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pencilpilot/core/models/guide_source.dart';
import 'package:pencilpilot/shared/widgets/guide_art.dart';

Uint8List _photo() {
  final image = img.Image(width: 1600, height: 1200);
  img.fill(image, color: img.ColorRgb8(235, 235, 235));
  return Uint8List.fromList(img.encodePng(image));
}

GuideSource _photoGuide(Uint8List bytes) =>
    GuideSource.photo(title: 'Photo guide', imageBytes: bytes);

Widget _host(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  testWidgets('decodes a guide at the size it is drawn, in device pixels', (tester) async {
    tester.view.physicalSize = const Size(800, 600);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _host(
        Center(
          child: SizedBox(
            width: 200,
            height: 200,
            child: GuideArt(guide: _photoGuide(_photo())),
          ),
        ),
      ),
    );

    final image = tester.widget<Image>(find.byType(Image));
    final provider = image.image as ResizeImage;

    // 200 logical at 2x, not the 1600 px the photo was taken at.
    expect(provider.width, 400);
    expect(provider.height, isNull);
  });

  testWidgets('never decodes a guide wider than the conversion cap', (tester) async {
    tester.view.physicalSize = const Size(2400, 1800);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _host(
        SizedBox(
          width: 800,
          height: 600,
          child: GuideArt(guide: _photoGuide(_photo())),
        ),
      ),
    );

    final image = tester.widget<Image>(find.byType(Image));
    final provider = image.image as ResizeImage;

    expect(provider.width, GuideArt.maxDecodeWidth);
  });

  testWidgets('draws a built-in motif without decoding anything', (tester) async {
    await tester.pumpWidget(
      _host(
        const SizedBox(
          width: 200,
          height: 200,
          child: GuideArt(guide: GuideSource.motif(title: 'Leaf', motif: GuideMotif.leaf)),
        ),
      ),
    );

    expect(find.byType(Image), findsNothing);
    expect(find.byType(CustomPaint), findsWidgets);
  });
}
