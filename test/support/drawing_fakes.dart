import 'package:flutter_riverpod/misc.dart';
import 'package:pencilpilot/core/drawings/drawing_store.dart';
import 'package:pencilpilot/core/models/drawing.dart';

/// The store a screen test gets, so saving a drawing never reaches a platform
/// channel. The real store is exercised by the persistence test.
class FakeDrawingStore implements DrawingStore {
  FakeDrawingStore([List<Drawing>? stored]) : stored = stored ?? <Drawing>[];

  List<Drawing> stored;
  int writes = 0;

  @override
  Future<List<Drawing>> read() async => List<Drawing>.unmodifiable(stored);

  @override
  Future<void> write(List<Drawing> drawings) async {
    stored = List<Drawing>.of(drawings);
    writes++;
  }
}

Override emptyDrawingStoreOverride() =>
    drawingStoreProvider.overrideWithValue(FakeDrawingStore());
