import 'package:flutter/foundation.dart';

import 'guide_source.dart';

/// One instruction inside a lesson. Lessons are data, not code (rules.md
/// section 2), so a new pack is a new record rather than a new screen.
@immutable
class LessonStep {
  const LessonStep({required this.title, required this.instruction});

  final String title;
  final String instruction;
}

@immutable
class LessonPack {
  const LessonPack({
    required this.id,
    required this.title,
    required this.level,
    required this.summary,
    required this.motif,
    required this.steps,
  });

  final String id;
  final String title;
  final String level;
  final String summary;
  final GuideMotif motif;
  final List<LessonStep> steps;

  GuideSource get guide => GuideSource.motif(title: title, motif: motif);
}
