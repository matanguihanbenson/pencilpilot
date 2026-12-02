import '../models/drawing.dart';
import '../models/guide_source.dart';
import '../models/lesson.dart';

/// The built-in guides and lessons the app ships with while content packs are
/// still being written. Data lives here, not inside a widget, so a pack can be
/// added without touching a screen (rules.md section 2).
const List<GuideTemplate> sampleGuides = <GuideTemplate>[
  GuideTemplate(id: 'guide-rings', title: 'Kitchen bowl', motif: GuideMotif.rings),
  GuideTemplate(id: 'guide-leaf', title: 'House plant', motif: GuideMotif.leaf),
  GuideTemplate(id: 'guide-vase', title: 'Vase and stem', motif: GuideMotif.vase),
  GuideTemplate(id: 'guide-arch', title: 'Window arch', motif: GuideMotif.arch),
];

const List<LessonPack> sampleLessons = <LessonPack>[
  LessonPack(
    id: 'lesson-first-lines',
    title: 'First lines',
    level: 'Start here',
    summary: 'Set the phone down, line up the guide, and trace one shape end to end.',
    motif: GuideMotif.rings,
    steps: <LessonStep>[
      LessonStep(
        title: 'Prop the phone',
        instruction: 'Stand the phone so the camera sees the whole sheet without holding it.',
      ),
      LessonStep(
        title: 'Place the guide',
        instruction: 'Drag and pinch the outline until it sits where the drawing will be.',
      ),
      LessonStep(
        title: 'Lock it',
        instruction: 'Lock the outline so it cannot shift while your hand rests on the paper.',
      ),
      LessonStep(
        title: 'Trace one line',
        instruction: 'Follow one edge from start to finish, then check it against the screen.',
      ),
    ],
  ),
  LessonPack(
    id: 'lesson-curves',
    title: 'Curves and circles',
    level: 'Practice',
    summary: 'Keep round shapes round by turning the paper, not the pencil.',
    motif: GuideMotif.leaf,
    steps: <LessonStep>[
      LessonStep(
        title: 'Find the widest point',
        instruction: 'Mark where the curve is widest before you draw any of it.',
      ),
      LessonStep(
        title: 'Draw the outline',
        instruction: 'Sketch the whole shape lightly before any part of it is darkened.',
      ),
      LessonStep(
        title: 'Check the gap',
        instruction: 'Compare your line with the guide and adjust while it is still soft.',
      ),
    ],
  ),
  LessonPack(
    id: 'lesson-contrast',
    title: 'Line weight',
    level: 'Next',
    summary: 'Make one line heavier than the rest so the drawing reads from across the room.',
    motif: GuideMotif.vase,
    steps: <LessonStep>[
      LessonStep(
        title: 'Pick the front edge',
        instruction: 'Decide which edge faces you, because that line carries the shape.',
      ),
      LessonStep(
        title: 'Light first',
        instruction: 'Trace every edge lightly, with the opacity slider turned down.',
      ),
      LessonStep(
        title: 'Then heavy',
        instruction: 'Go over the front edge once more with a firmer pencil.',
      ),
      LessonStep(
        title: 'Clean up',
        instruction: 'Erase the lightest guide marks that no longer help the shape.',
      ),
    ],
  ),
];
