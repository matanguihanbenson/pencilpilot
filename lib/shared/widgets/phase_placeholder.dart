import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';

/// Renders a destination that a later phase will build. It exists so the
/// scaffold can be run and inspected without inventing product screens or copy:
/// the only text it shows is the screen name from spec Section 3 plus a note
/// that this is scaffolding.
class PhasePlaceholder extends StatelessWidget {
  const PhasePlaceholder({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, style: Theme.of(context).textTheme.headlineSmall, textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Phase 0 scaffold',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.paperDim),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
