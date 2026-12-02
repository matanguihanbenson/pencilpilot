import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/guide_source.dart';

/// The guide the trace screen draws. Home, the outline studio, lessons and the
/// library all set it through [TraceGuideController.show] before opening the trace
/// route, so none of them passes a route argument and the trace screen keeps
/// one source for its picture.
final traceGuideProvider =
    NotifierProvider<TraceGuideController, GuideSource?>(TraceGuideController.new);

class TraceGuideController extends Notifier<GuideSource?> {
  @override
  GuideSource? build() => null;

  /// Null means a blank sheet, which is what home's start action opens.
  void show(GuideSource? guide) => state = guide;
}
