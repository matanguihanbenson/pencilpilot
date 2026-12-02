import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../core/models/guide_source.dart';
import 'app_card.dart';
import 'guide_art.dart';

/// One saved drawing, shown the same way in the library, the gallery and home.
/// The paper surface is the token, so a tile is a guide on a sheet rather than a
/// coloured block.
class DrawingTile extends StatelessWidget {
  const DrawingTile({
    super.key,
    required this.title,
    this.motif,
    this.subtitle,
    this.onTap,
    this.onDelete,
  });

  final String title;
  final GuideMotif? motif;
  final String? subtitle;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadii.control),
              child: ColoredBox(
                color: AppColors.paper,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  child: Center(
                    child: GuideArt(
                      guide: GuideSource.motif(
                        title: title,
                        motif: motif ?? GuideMotif.rings,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.ink),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        style: theme.textTheme.labelSmall?.copyWith(color: AppColors.ink),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
              if (onDelete != null)
                IconButton(
                  onPressed: onDelete,
                  tooltip: 'Delete',
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.delete_outline, color: AppColors.danger),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
