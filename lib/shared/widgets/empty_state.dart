import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../brand/brand_assets.dart';

const emptyStateMascotKey = ValueKey('empty-state-mascot');

/// The one empty state. Library, gallery, lessons and the outline studio all
/// need "nothing here yet, do this next", so the shape and the spacing come from
/// one widget instead of four near copies.
class EmptyState extends StatelessWidget {
  static const _mascotSize = 96.0;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
    this.mascot = false,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  /// Shows the pencil mascot instead of the icon. Used where an empty screen is
  /// the user's first impression (the library and the gallery), and left off
  /// where the icon carries meaning the mascot would lose (D-069).
  final bool mascot;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (mascot)
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadii.sticker),
                child: Image.asset(
                  BrandAssets.mascot,
                  key: emptyStateMascotKey,
                  width: _mascotSize,
                  height: _mascotSize,
                  cacheWidth: (_mascotSize * MediaQuery.devicePixelRatioOf(context)).round(),
                  fit: BoxFit.cover,
                  filterQuality: FilterQuality.medium,
                ),
              )
            else
              Icon(icon, size: theme.iconTheme.size ?? 24, color: AppColors.paperDim),
            const SizedBox(height: AppSpacing.md),
            Text(title, style: theme.textTheme.titleMedium, textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.sm),
            Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.paperDim),
              textAlign: TextAlign.center,
            ),
            if (action != null) ...[
              const SizedBox(height: AppSpacing.lg),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
