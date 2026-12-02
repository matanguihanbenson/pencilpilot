import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/sample_catalog.dart';
import '../drawings/drawing_store.dart';
import '../logging/app_log.dart';
import '../models/drawing.dart';
import '../models/guide_source.dart';
import '../models/lesson.dart';

final guideTemplatesProvider = Provider<List<GuideTemplate>>((ref) => sampleGuides);

final lessonsProvider = Provider<List<LessonPack>>((ref) => sampleLessons);

/// The lesson the player route shows. A route argument would be the other
/// option, but the app has no deep links (D-018), and a controller keeps the
/// player free of its own copy of the pack.
final selectedLessonProvider =
    NotifierProvider<SelectedLessonController, LessonPack?>(SelectedLessonController.new);

class SelectedLessonController extends Notifier<LessonPack?> {
  @override
  LessonPack? build() => null;

  void select(LessonPack lesson) => state = lesson;
}

/// The drawings read from the store before the first frame, overridden by
/// `main` (D-077). The provider is separate so every test gets an empty library
/// without a platform channel, and the controller still starts with a list
/// rather than filling one in later and flashing an empty gallery on launch.
final restoredDrawingsProvider = Provider<List<Drawing>>((ref) => const <Drawing>[]);

/// The single writer for drawings. Deletes are soft (rules.md section 6), so
/// every delete can be undone through the toast that reports it, and every
/// change is written to the store so a relaunch keeps it (D-077).
final drawingsProvider = NotifierProvider<DrawingsController, List<Drawing>>(DrawingsController.new);

class DrawingsController extends Notifier<List<Drawing>> {
  int _sequence = 0;
  Future<void> _pendingWrite = Future<void>.value();

  /// The last write, so a caller that must not lose a drawing (or a test) can
  /// wait for it. Mutations stay synchronous: a save is visible immediately and
  /// durable a moment later.
  Future<void> get saved => _pendingWrite;

  @override
  List<Drawing> build() {
    final restored = ref.watch(restoredDrawingsProvider);
    _sequence = _nextSequence(restored);
    return restored;
  }

  List<Drawing> get active => state.where((drawing) => !drawing.isDeleted).toList(growable: false);

  Drawing save({required String title, GuideMotif? motif}) {
    final drawing = Drawing(
      id: 'drawing-${_sequence++}',
      title: title,
      createdAt: DateTime.now(),
      motif: motif,
    );
    state = <Drawing>[drawing, ...state];
    _persist();
    return drawing;
  }

  void softDelete(String id) {
    final at = DateTime.now();
    state = <Drawing>[
      for (final drawing in state)
        drawing.id == id ? drawing.softDeleted(at) : drawing,
    ];
    _persist();
  }

  void restore(String id) {
    state = <Drawing>[
      for (final drawing in state)
        drawing.id == id ? drawing.restored() : drawing,
    ];
    _persist();
  }

  void softDeleteAll() {
    final at = DateTime.now();
    state = <Drawing>[
      for (final drawing in state) drawing.isDeleted ? drawing : drawing.softDeleted(at),
    ];
    _persist();
  }

  void restoreAll() {
    state = <Drawing>[for (final drawing in state) drawing.restored()];
    _persist();
  }

  /// New ids continue past whatever the store returned, so a relaunch cannot
  /// reuse `drawing-0` and give two drawings one id.
  int _nextSequence(List<Drawing> drawings) {
    var next = 0;
    for (final drawing in drawings) {
      final suffix = drawing.id.startsWith('drawing-') ? drawing.id.substring('drawing-'.length) : null;
      final value = suffix == null ? null : int.tryParse(suffix);
      if (value != null && value >= next) next = value + 1;
    }
    return next;
  }

  /// Writes are chained so two quick changes cannot land out of order, and a
  /// failed write is logged without dropping what is already on screen.
  void _persist() {
    final snapshot = List<Drawing>.unmodifiable(state);
    final store = ref.read(drawingStoreProvider);

    _pendingWrite = _pendingWrite.then((_) => store.write(snapshot)).catchError((Object error) {
      AppLog.info('drawings_write_failed: $error');
    });
  }
}
