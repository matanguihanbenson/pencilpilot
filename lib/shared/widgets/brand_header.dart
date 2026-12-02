import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../brand/brand_assets.dart';

const brandMascotKey = ValueKey('brand-mascot');

/// The top of Home: the pencil mascot on its sunny sticker beside the one line
/// that says what the app is for. Drawn once, from the same asset the launcher
/// icon comes from, so the app and the icon agree (D-069).
class BrandHeader extends StatelessWidget {
  const BrandHeader({super.key, required this.tagline});

  final String tagline;

  /// The sticker is drawn at this fraction of its asset size, in device pixels,
  /// so a phone never decodes the full 640px artwork for a thumbnail.
  static const _size = 84.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pixelRatio = MediaQuery.devicePixelRatioOf(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadii.sticker),
          child: Image.asset(
            BrandAssets.mascot,
            key: brandMascotKey,
            width: _size,
            height: _size,
            cacheWidth: (_size * pixelRatio).round(),
            fit: BoxFit.cover,
            filterQuality: FilterQuality.medium,
          ),
        ),
        const SizedBox(width: AppSpacing.lg),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'PencilPilot',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                  color: AppColors.paper,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                tagline,
                style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.paperDim),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
