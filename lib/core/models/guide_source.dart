import 'package:flutter/foundation.dart';

/// The abstract shapes the built-in guides use until template packs exist. They
/// are ours: simple geometry drawn from the paint size, not artwork from any
/// source (rules.md section 11).
enum GuideMotif { rings, leaf, vase, arch }

/// What the trace stage paints behind the overlay: a photo the user converted
/// to an outline, or one of the built-in abstractions above. Photo bytes stay on
/// the device and are never uploaded (D-006).
@immutable
class GuideSource {
  const GuideSource.photo({required this.title, required this.imageBytes}) : motif = null;

  const GuideSource.motif({required this.title, required this.motif}) : imageBytes = null;

  final String title;
  final Uint8List? imageBytes;
  final GuideMotif? motif;

  bool get isPhoto => imageBytes != null;
}
