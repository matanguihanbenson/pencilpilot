import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../core/app_info.dart';

const paywallCtaKey = ValueKey('paywall-cta');
const paywallRestoreKey = ValueKey('paywall-restore');

/// What Pro will include, shown with no way to buy yet. Purchases and the
/// entitlement check are Phase 3 behind a server (D-048, D-052), so this screen
/// deliberately has no store call, no price and no unlock: a button that cannot
/// complete a purchase would be worse than a clear note.
class PaywallScreen extends StatelessWidget {
  const PaywallScreen({super.key});

  static const List<({String label, String free, String pro})> _rows = [
    (label: 'Lessons', free: 'All of them', pro: 'All of them'),
    (label: 'Photo to sketch', free: 'Included', pro: 'Included'),
    (label: 'Saved drawings', free: '20', pro: 'Unlimited'),
    (label: 'Template packs', free: 'Starter pack', pro: 'Every pack'),
    (label: 'Ad free', free: 'Always', pro: 'Always'),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('PencilPilot Pro', maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Text('PencilPilot Pro', style: theme.textTheme.headlineSmall),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'More room for drawings and every template pack, on top of everything the free tier already gives you.',
            style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.paperDim),
          ),
          const SizedBox(height: AppSpacing.xl),
          DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.charcoalRaised,
              borderRadius: BorderRadius.circular(AppRadii.card),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Expanded(child: SizedBox.shrink()),
                      Expanded(
                        child: Text(
                          'Free',
                          style: theme.textTheme.labelLarge,
                          textAlign: TextAlign.center,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          'Pro',
                          style: theme.textTheme.labelLarge?.copyWith(color: AppColors.amber),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                  for (final row in _rows)
                    Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.md),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              row.label,
                              style: theme.textTheme.bodyMedium,
                              maxLines: 2,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              row.free,
                              style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.paperDim),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              row.pro,
                              style: theme.textTheme.bodyMedium,
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          const FilledButton(
            key: paywallCtaKey,
            onPressed: null,
            child: Text('Purchases open in a later update'),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Nothing is charged today. Pro is never switched on by this app alone: it comes from a store purchase checked by our server.',
            style: theme.textTheme.bodySmall?.copyWith(color: AppColors.paperDim),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.lg),
          const TextButton(
            key: paywallRestoreKey,
            onPressed: null,
            child: Text('Restore purchases'),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'Version ${AppInfo.version}',
            style: theme.textTheme.labelSmall?.copyWith(color: AppColors.paperDim),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
