import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image/image.dart' as img;

import '../../app/theme/app_colors.dart';
import '../../core/errors/app_error_code.dart';
import '../../core/errors/app_failure.dart';

/// The input of one conversion, as a class so it can be sent to an isolate.
@immutable
class OutlineRequest {
  const OutlineRequest({required this.photo, required this.detail});

  final Uint8List photo;

  /// 0.2 is the plainest line set, 2.0 keeps the faintest edges.
  final double detail;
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
  final sheet = img.Image(width: edges.width, height: edges.height, numChannels: 4);
  const ink = AppColors.ink;
  final inkRed = (ink.r * 255).round();
  final inkGreen = (ink.g * 255).round();
  final inkBlue = (ink.b * 255).round();
  final gain = 1.9 * request.detail.clamp(0.2, 2.0);
  var inkPixels = 0;

  for (var y = 0; y < edges.height; y++) {
    for (var x = 0; x < edges.width; x++) {
      final magnitude = edges.getPixel(x, y).r.toDouble();
      final alpha = (magnitude * gain).clamp(0.0, 255.0).round();
      if (alpha <= 12) continue;
      sheet.setPixelRgba(x, y, inkRed, inkGreen, inkBlue, alpha);
      inkPixels++;
    }
  }

  if (inkPixels == 0) {
    throw const AppFailure(
      AppErrorCode.conversionNoDetail,
      detail: 'edge coverage below floor',
    );
  }

  return Uint8List.fromList(img.encodePng(sheet));
}

/// Longest side of the working copy. Big enough to trace from, small enough
/// that the conversion stays quick and the guide stays light in memory.
const _maxWorkingSide = 1100;

/// Runs a conversion off the frame thread. A provider rather than a direct call
/// so tests can answer with a fixed image and no isolate.
final outlineConverterProvider = Provider<OutlineConverter>((ref) => const OutlineConverter());

class OutlineConverter {
  const OutlineConverter();

  Future<Uint8List> convert(Uint8List photo, {required double detail}) {
    return compute(outlineFromPhoto, OutlineRequest(photo: photo, detail: detail));
  }
}
