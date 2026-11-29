import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';

/// The one card used by grids and lists. Colour, radius and border come from the
/// card theme; the padding comes from [AppSpacing.cardPadding] here, because
/// neither Card nor CardThemeData can carry it. Taps are handled inside the card
/// so the ink is clipped to the themed radius instead of the parent guessing.
class AppCard extends StatelessWidget {
  const AppCard({super.key, required this.child, this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      child: child,
    );

    return Card(
      clipBehavior: Clip.antiAlias,
      child: onTap == null ? content : InkWell(onTap: onTap, child: content),
    );
  }
}
