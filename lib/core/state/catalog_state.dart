import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/sample_catalog.dart';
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

/// The single writer for drawings. Deletes are soft (rules.md section 6), so
/// every delete can be undone through the toast that reports it.
final drawingsProvider = NotifierProvider<DrawingsController, List<Drawing>>(DrawingsController.new);

class DrawingsController extends Notifier<List<Drawing>> {
  int _sequence = 0;

  @override
  List<Drawing> build() => const <Drawing>[];

  List<Drawing> get active => state.where((drawing) => !drawing.isDeleted).toList(growable: false);

  Drawing save({required String title, GuideMotif? motif}) {
    final drawing = Drawing(
      id: 'drawing-${_sequence++}',
      title: title,
      createdAt: DateTime.now(),
      motif: motif,
    );
    state = <Drawing>[drawing, ...state];
    return drawing;
  }

  void softDelete(String id) {
    final at = DateTime.now();
    state = <Drawing>[
      for (final drawing in state)
        drawing.id == id ? drawing.softDeleted(at) : drawing,
    ];
  }

  void restore(String id) {
    state = <Drawing>[
      for (final drawing in state)
        drawing.id == id ? drawing.restored() : drawing,
    ];
  }

  void softDeleteAll() {
    final at = DateTime.now();
    state = <Drawing>[
      for (final drawing in state) drawing.isDeleted ? drawing : drawing.softDeleted(at),
    ];
  }

  void restoreAll() {
    state = <Drawing>[for (final drawing in state) drawing.restored()];
  }
}
