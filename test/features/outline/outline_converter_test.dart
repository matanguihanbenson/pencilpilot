import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pencilpilot/core/errors/app_error_code.dart';
import 'package:pencilpilot/core/errors/app_failure.dart';
import 'package:pencilpilot/features/outline/outline_converter.dart';

Uint8List _photoWithSquare() {
  final image = img.Image(width: 40, height: 40);
  img.fill(image, color: img.ColorRgb8(255, 255, 255));
  img.fillRect(
    image,
    x1: 10,
    y1: 10,
    x2: 30,
    y2: 30,
    color: img.ColorRgb8(0, 0, 0),
  );
  return Uint8List.fromList(img.encodePng(image));
}

void main() {
  test('a photo with an edge becomes ink on a transparent page', () {
    final outline = outlineFromPhoto(OutlineRequest(photo: _photoWithSquare(), detail: 1));
    final decoded = img.decodeImage(outline);

    expect(decoded, isNotNull);
    expect(decoded!.width, 40);
    expect(decoded.height, 40);

    var inkPixels = 0;
    for (final pixel in decoded) {
      if (pixel.a > 0) inkPixels += 1;
    }
    expect(inkPixels, greaterThan(0));
  });

  test('a blank photo is a coded no-detail failure', () {
    final blank = img.Image(width: 20, height: 20);
    img.fill(blank, color: img.ColorRgb8(255, 255, 255));

    expect(
      () => outlineFromPhoto(
        OutlineRequest(photo: Uint8List.fromList(img.encodePng(blank)), detail: 1),
      ),
      throwsA(
        isA<AppFailure>().having((failure) => failure.code, 'code', AppErrorCode.conversionNoDetail),
      ),
    );
  });

  test('something that is not an image is a coded unsupported failure', () {
    expect(
      () => outlineFromPhoto(OutlineRequest(photo: Uint8List.fromList(<int>[1, 2, 3]), detail: 1)),
      throwsA(
        isA<AppFailure>().having(
          (failure) => failure.code,
          'code',
          AppErrorCode.imageUnsupported,
        ),
      ),
    );
  });

  test('a large photo is cut down to a working size', () {
    final large = img.Image(width: 30, height: 10);
    img.fill(large, color: img.ColorRgb8(255, 255, 255));
    img.fillRect(large, x1: 6, y1: 2, x2: 24, y2: 8, color: img.ColorRgb8(0, 0, 0));

    final outline = outlineFromPhoto(
      OutlineRequest(photo: Uint8List.fromList(img.encodePng(large)), detail: 1),
    );
    final decoded = img.decodeImage(outline)!;

    expect(decoded.width, 30);
    expect(decoded.height, 10);
  });
}
