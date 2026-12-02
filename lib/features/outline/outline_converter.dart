import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image/image.dart' as img;

import '../../app/theme/app_colors.dart';
import '../../core/errors/app_error_code.dart';
import '../../core/errors/app_failure.dart';

/// The thinnest and thickest a guide line may be, in working pixels. Both ends
/// stay a line rather than a blob, so the outline is traceable at either (D-064).
const minOutlineThickness = 1.0;
const maxOutlineThickness = 4.0;

/// The input of one conversion, as a class so it can be sent to an isolate.
@immutable
class OutlineRequest {
  const OutlineRequest({required this.photo, required this.detail, this.thickness = minOutlineThickness});

  final Uint8List photo;

  /// 0.2 is the plainest line set, 2.0 keeps the faintest edges.
  final double detail;

  /// How wide the ink is, in working pixels: 1 is the hairline the edges find,
  /// 4 is a bold pencil. Thicker ink is the edge mask grown by a radius.
  final double thickness;
}

/// Turns a photo into ink lines on a transparent page, entirely on the device
/// (D-006). The steps are deliberate: decode, honour the camera's orientation,
/// cap the working size, find the edges, then keep only the ink.
///
/// A top-level function because `compute` needs one.
Uint8List outlineFromPhoto(OutlineRequest request) {
  final decoded = img.decodeImage(request.photo);
  if (decoded == null) {
    throw const AppFailure(AppErrorCode.imageUnsupported, detail: 'decode returned no bitmap');
  }

  var source = img.bakeOrientation(decoded);
  final longest = math.max(source.width, source.height);
  if (longest > _maxWorkingSide) {
    final scale = _maxWorkingSide / longest;
    source = img.copyResize(
      source,
      width: math.max(1, (source.width * scale).round()),
      height: math.max(1, (source.height * scale).round()),
      interpolation: img.Interpolation.average,
    );
  }

  final edges = img.sobel(img.grayscale(source));
  final width = edges.width;
  final height = edges.height;
  final gain = 1.9 * request.detail.clamp(0.2, 2.0);

  // The edges become an alpha mask first, so thickness is one pass over that
  // mask rather than a second detection with different numbers.
  var mask = Uint8List(width * height);
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      final magnitude = edges.getPixel(x, y).r.toDouble();
      mask[y * width + x] = (magnitude * gain).clamp(0.0, 255.0).round();
    }
  }

  // A thicker line is the mask grown by a radius, measured against the capped
  // working size so a small photo and a large one thicken alike. A radius of
  // one is guaranteed as soon as the line is above hairline, so a small photo
  // thickens too, and the cap keeps the boldest setting a line rather than a
  // blob.
  final workingLongest = math.max(width, height);
  final extra = request.thickness.clamp(minOutlineThickness, maxOutlineThickness) - 1;
  final radius = extra <= 0
      ? 0
      : (extra * workingLongest / _maxWorkingSide).ceil().clamp(0, 4);
  if (radius > 0) {
    mask = _dilate(mask, width, height, radius);
  }

  final sheet = img.Image(width: width, height: height, numChannels: 4);
  const ink = AppColors.ink;
  final inkRed = (ink.r * 255).round();
  final inkGreen = (ink.g * 255).round();
  final inkBlue = (ink.b * 255).round();
  var inkPixels = 0;

  for (var index = 0; index < mask.length; index++) {
    final alpha = mask[index];
    if (alpha <= 12) continue;
    final x = index % width;
    final y = index ~/ width;
    sheet.setPixelRgba(x, y, inkRed, inkGreen, inkBlue, alpha);
    inkPixels++;
  }

  if (inkPixels == 0) {
    throw const AppFailure(
      AppErrorCode.conversionNoDetail,
      detail: 'edge coverage below floor',
    );
  }

  return Uint8List.fromList(img.encodePng(sheet));
}

/// Grows an alpha mask by [radius] in both axes, keeping the strongest alpha in
/// reach of each pixel. Separable (a horizontal pass, then a vertical one), so
/// the cost is linear in the radius instead of quadratic.
Uint8List _dilate(Uint8List mask, int width, int height, int radius) {
  final horizontal = Uint8List(mask.length);
  for (var y = 0; y < height; y++) {
    final row = y * width;
    for (var x = 0; x < width; x++) {
      final from = math.max(0, x - radius);
      final to = math.min(width - 1, x + radius);
      var best = 0;
      for (var i = from; i <= to; i++) {
        final value = mask[row + i];
        if (value > best) best = value;
      }
      horizontal[row + x] = best;
    }
  }

  final grown = Uint8List(mask.length);
  for (var x = 0; x < width; x++) {
    for (var y = 0; y < height; y++) {
      final from = math.max(0, y - radius);
      final to = math.min(height - 1, y + radius);
      var best = 0;
      for (var i = from; i <= to; i++) {
        final value = horizontal[i * width + x];
        if (value > best) best = value;
      }
      grown[y * width + x] = best;
    }
  }

  return grown;
}

/// Longest side of the working copy. Big enough to trace from, small enough
/// that the conversion stays quick and the guide stays light in memory.
const _maxWorkingSide = 1100;

/// Runs a conversion off the frame thread. A provider rather than a direct call
/// so tests can answer with a fixed image and no isolate.
final outlineConverterProvider = Provider<OutlineConverter>((ref) => const OutlineConverter());

class OutlineConverter {
  const OutlineConverter();

  Future<Uint8List> convert(
    Uint8List photo, {
    required double detail,
    required double thickness,
  }) {
    return compute(
      outlineFromPhoto,
      OutlineRequest(photo: photo, detail: detail, thickness: thickness),
    );
  }
}
