import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/router.dart';
import '../../app/theme/app_colors.dart';
import '../../core/models/lesson.dart';
import '../../core/state/catalog_state.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/section_header.dart';

/// The lesson packs: short step sequences that teach one part of tracing. The
/// packs are data (D-002, rules.md section 2), so a new one needs no new screen.
class LessonsScreen extends ConsumerWidget {
  const LessonsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lessons = ref.watch(lessonsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Lessons', maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          const SectionHeader(title: 'Start with one shape'),
          for (final lesson in lessons) ...[
            LessonCard(
              lesson: lesson,
              onTap: () {
                ref.read(selectedLessonProvider.notifier).select(lesson);
                Navigator.of(context).pushNamed(AppRoutes.lessonPlayer);
              },
            ),
            const SizedBox(height: AppSpacing.md),
          ],
        ],
      ),
    );
  }
}

class LessonCard extends StatelessWidget {
  const LessonCard({super.key, required this.lesson, required this.onTap});

  final LessonPack lesson;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // A wrap rather than a row: at the largest system text setting the
          // level and the step count no longer fit side by side on a small
          // phone, so the count drops to its own line instead of overflowing.
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.md,
            children: [
              Text(
                lesson.level,
                style: theme.textTheme.labelMedium?.copyWith(color: AppColors.amber),
              ),
              Text(
                '${lesson.steps.length} steps',
                style: theme.textTheme.labelMedium?.copyWith(color: AppColors.ink),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(lesson.title, style: theme.textTheme.titleMedium?.copyWith(color: AppColors.ink)),
          const SizedBox(height: AppSpacing.sm),
          Text(lesson.summary, style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.ink)),
        ],
      ),
    );
  }
}
