import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/router.dart';
import '../../app/theme/app_colors.dart';
import '../../core/models/drawing.dart';
import '../../core/models/guide_source.dart';
import '../../core/state/catalog_state.dart';
import '../../core/state/guide_provider.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/drawing_grid.dart';
import '../../shared/widgets/drawing_tile.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/section_header.dart';

const homeStartTracingKey = ValueKey('home-start-tracing');
const homePhotoToSketchKey = ValueKey('home-photo-to-sketch');
const homeLessonsKey = ValueKey('home-lessons');
const homeProKey = ValueKey('home-pro');

/// The first screen: the one action that matters (trace something), the two ways
/// to get a guide, and what the user made most recently. Nothing here needs a
/// network, an account or a purchase (rules.md section 8).
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final drawings = ref.watch(drawingsProvider).where((drawing) => !drawing.isDeleted).toList();
    final recent = drawings.take(4).toList(growable: false);

    return Scaffold(
      appBar: AppBar(
        title: const Text('PencilPilot', maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            key: homeProKey,
            tooltip: 'PencilPilot Pro',
            onPressed: () => Navigator.of(context).pushNamed(AppRoutes.paywall),
            icon: const Icon(Icons.workspace_premium_outlined),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => Navigator.of(context).pushNamed(AppRoutes.settings),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Text(
            'Pick a picture, trace it, hold a real drawing.',
            style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.paperDim),
          ),
          const SizedBox(height: AppSpacing.lg),
          FilledButton.icon(
            key: homeStartTracingKey,
            // Start tracing is always a new session: any guide loaded before
            // (the studio's last outline, a lesson, a saved drawing) is
            // dropped, and the outline picker opens so the new trace starts
            // from a chosen outline rather than resuming the old one
            // (D-063, D-065).
            onPressed: () {
              ref.read(traceGuideProvider.notifier).show(null);
              Navigator.of(context).pushNamed(AppRoutes.outlineStudio);
            },
            icon: const Icon(Icons.draw_outlined),
            label: const Text('Start tracing'),
          ),
          const SizedBox(height: AppSpacing.xl),
          const SectionHeader(title: 'Make a guide'),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            children: [
              _ActionCard(
                cardKey: homePhotoToSketchKey,
                icon: Icons.image_outlined,
                title: 'Photo to sketch',
                detail: 'Turn one of your photos into a line guide.',
                onTap: () => Navigator.of(context).pushNamed(AppRoutes.outlineStudio),
              ),
              _ActionCard(
                cardKey: homeLessonsKey,
                icon: Icons.menu_book_outlined,
                title: 'Lessons',
                detail: 'Short steps for steady lines and round shapes.',
                onTap: () => Navigator.of(context).pushNamed(AppRoutes.lessons),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          SectionHeader(
            title: 'Recent drawings',
            trailing: drawings.isEmpty
                ? null
                : Text(
                    '${drawings.length}',
                    style: theme.textTheme.labelMedium?.copyWith(color: AppColors.paperDim),
                  ),
          ),
          if (recent.isEmpty)
            const EmptyState(
              icon: Icons.draw_outlined,
              title: 'Nothing saved yet',
              message: 'Trace a picture and save it, and it will be waiting here.',
            )
          else
            DrawingGrid(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              itemCount: recent.length,
              itemBuilder: (context, index) {
                final drawing = recent[index];
                return DrawingTile(
                  title: drawing.title,
                  motif: drawing.motif,
                  onTap: () => _openDrawing(context, ref, drawing),
                );
              },
            ),
        ],
      ),
    );
  }

  void _openDrawing(BuildContext context, WidgetRef ref, Drawing drawing) {
    ref.read(traceGuideProvider.notifier).show(
          GuideSource.motif(
            title: drawing.title,
            motif: drawing.motif ?? GuideMotif.rings,
          ),
        );
    Navigator.of(context).pushNamed(AppRoutes.traceSession);
  }
}

/// An action card that takes the width its row can give: half the row on a
/// phone held up, the full row on a narrow one (rules.md section 12).
class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.cardKey,
    required this.icon,
    required this.title,
    required this.detail,
    required this.onTap,
  });

  final Key cardKey;
  final IconData icon;
  final String title;
  final String detail;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppCard(
      key: cardKey,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppColors.ink),
          const SizedBox(height: AppSpacing.sm),
          Text(title, style: theme.textTheme.titleSmall?.copyWith(color: AppColors.ink)),
          const SizedBox(height: AppSpacing.sm),
          Text(detail, style: theme.textTheme.bodySmall?.copyWith(color: AppColors.ink)),
        ],
      ),
    );
  }
}
