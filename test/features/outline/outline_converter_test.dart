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

img.Image _decode(Uint8List outline) => img.decodeImage(outline)!;

int _inkCount(img.Image page) {
  var inked = 0;
  for (final pixel in page) {
    if (pixel.a > 0) inked += 1;
  }
  return inked;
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

  test('a thicker setting inks more of the page than a hairline', () {
    final thin = _decode(
      outlineFromPhoto(
        OutlineRequest(photo: _photoWithSquare(), detail: 1, thickness: minOutlineThickness),
      ),
    );
    final thick = _decode(
      outlineFromPhoto(
        OutlineRequest(photo: _photoWithSquare(), detail: 1, thickness: maxOutlineThickness),
      ),
    );

    expect(thick.width, thin.width);
    expect(thick.height, thin.height);
    expect(_inkCount(thick), greaterThan(_inkCount(thin)));
  });

  test('thick ink keeps every line the hairline found, so nothing is lost', () {
    final thin = _decode(
      outlineFromPhoto(
        OutlineRequest(photo: _photoWithSquare(), detail: 1, thickness: minOutlineThickness),
      ),
    );
    final thick = _decode(
      outlineFromPhoto(
        OutlineRequest(photo: _photoWithSquare(), detail: 1, thickness: maxOutlineThickness),
      ),
    );

    for (var y = 0; y < thin.height; y++) {
      for (var x = 0; x < thin.width; x++) {
        if (thin.getPixel(x, y).a == 0) continue;
        expect(thick.getPixel(x, y).a, greaterThan(0), reason: 'thin ink at $x,$y vanished at the boldest setting');
      }
    }
  });

  test('even the boldest guide leaves most of the page open to draw on', () {
    final thick = _decode(
      outlineFromPhoto(
        OutlineRequest(photo: _photoWithSquare(), detail: 1, thickness: maxOutlineThickness),
      ),
    );
    final coverage = _inkCount(thick) / (thick.width * thick.height);

    expect(coverage, lessThan(0.6));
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
