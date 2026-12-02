import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/router.dart';
import '../../app/theme/app_colors.dart';
import '../../core/models/guide_source.dart';
import '../../core/state/catalog_state.dart';
import '../../core/state/guide_provider.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/guide_art.dart';

const lessonNextKey = ValueKey('lesson-next');
const lessonBackKey = ValueKey('lesson-back');
const lessonStartTracingKey = ValueKey('lesson-start-tracing');

/// One lesson, one step at a time, ending in a trace session with that lesson's
/// guide loaded, so a lesson is never a dead end.
class LessonPlayerScreen extends ConsumerStatefulWidget {
  const LessonPlayerScreen({super.key});

  @override
  ConsumerState<LessonPlayerScreen> createState() => _LessonPlayerScreenState();
}

class _LessonPlayerScreenState extends ConsumerState<LessonPlayerScreen> {
  int _step = 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final lesson = ref.watch(selectedLessonProvider);

    if (lesson == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Lesson')),
        body: const EmptyState(
          icon: Icons.menu_book_outlined,
          title: 'Pick a lesson first',
          message: 'Lessons open from the lessons list.',
        ),
      );
    }

    final step = lesson.steps[_step];
    final isLast = _step == lesson.steps.length - 1;

    return Scaffold(
      appBar: AppBar(
        title: Text(lesson.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      body: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Center(
                child: AspectRatio(
                  aspectRatio: 10 / 13,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.paper,
                      borderRadius: BorderRadius.circular(AppRadii.card),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: GuideArt(guide: lesson.guide),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Step ${_step + 1} of ${lesson.steps.length}',
                  style: theme.textTheme.labelMedium?.copyWith(color: AppColors.paperDim),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(step.title, style: theme.textTheme.titleMedium),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  step.instruction,
                  style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.paperDim),
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: [
                    if (_step > 0)
                      TextButton(
                        key: lessonBackKey,
                        onPressed: () => setState(() => _step--),
                        child: const Text('Back'),
                      ),
                    const Spacer(),
                    if (isLast)
                      FilledButton.icon(
                        key: lessonStartTracingKey,
                        onPressed: () => _startTracing(lesson.guide),
                        icon: const Icon(Icons.draw_outlined),
                        label: const Text('Start tracing'),
                      )
                    else
                      FilledButton(
                        key: lessonNextKey,
                        onPressed: () => setState(() => _step++),
                        child: const Text('Next'),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _startTracing(GuideSource guide) {
    ref.read(traceGuideProvider.notifier).show(guide);
    Navigator.of(context).pushNamed(AppRoutes.traceSession);
  }
}
