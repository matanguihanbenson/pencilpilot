import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/router.dart';
import '../../app/theme/app_colors.dart';
import '../../core/app_info.dart';
import '../../core/state/catalog_state.dart';
import '../../core/state/user_preferences.dart';
import '../../shared/toast/toast_queue.dart';
import '../../shared/widgets/section_header.dart';

const settingsStartWithGridKey = ValueKey('settings-start-with-grid');
const settingsOpacitySliderKey = ValueKey('settings-default-opacity');
const settingsClearDrawingsKey = ValueKey('settings-clear-drawings');
const settingsRestorePurchasesKey = ValueKey('settings-restore-purchases');

/// Local settings and the purchase entry points. Everything here acts on this
/// device only; the purchase row opens the plan screen, and Restore purchases is
/// visibly unavailable until the server-verified check exists (D-048).
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final preferences = ref.watch(userPreferencesProvider);
    final savedDrawings = ref.watch(drawingsProvider).where((drawing) => !drawing.isDeleted).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings', maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          const SectionHeader(title: 'Tracing'),
          SwitchListTile(
            key: settingsStartWithGridKey,
            contentPadding: EdgeInsets.zero,
            value: preferences.startWithGrid,
            onChanged: ref.read(userPreferencesProvider.notifier).setStartWithGrid,
            title: const Text('Start with the thirds grid'),
            subtitle: const Text('The grid is a guide, and it can be turned off at any time.'),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text('Default outline opacity', style: theme.textTheme.bodyLarge),
                    ),
                    Text(
                      '${(preferences.defaultOpacity * 100).round()}%',
                      style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.paperDim),
                    ),
                  ],
                ),
                Slider(
                  key: settingsOpacitySliderKey,
                  value: preferences.defaultOpacity,
                  min: UserPreferencesController.minOpacity,
                  max: UserPreferencesController.maxOpacity,
                  semanticFormatterCallback: (value) => '${(value * 100).round()}%',
                  onChanged: ref.read(userPreferencesProvider.notifier).setDefaultOpacity,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          const SectionHeader(title: 'Drawings'),
          ListTile(
            key: settingsClearDrawingsKey,
            contentPadding: EdgeInsets.zero,
            enabled: savedDrawings > 0,
            leading: const Icon(Icons.delete_sweep_outlined),
            title: const Text('Clear all drawings'),
            subtitle: Text(
              savedDrawings == 0 ? 'There is nothing saved yet.' : '$savedDrawings saved on this device.',
            ),
            onTap: () => _confirmClear(context, ref),
          ),
          const SizedBox(height: AppSpacing.lg),
          const SectionHeader(title: 'Purchases'),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.workspace_premium_outlined),
            title: const Text('PencilPilot Pro'),
            subtitle: const Text('What the paid tier will include.'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).pushNamed(AppRoutes.paywall),
          ),
          const ListTile(
            key: settingsRestorePurchasesKey,
            contentPadding: EdgeInsets.zero,
            enabled: false,
            leading: Icon(Icons.restore),
            title: Text('Restore purchases'),
            subtitle: Text('Purchases open in a later update.'),
          ),
          const SizedBox(height: AppSpacing.lg),
          const SectionHeader(title: 'About'),
          const ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.info_outline),
            title: Text('Version'),
            subtitle: Text(AppInfo.version),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Photos and drawings stay on this device. Nothing is uploaded.',
            style: theme.textTheme.bodySmall?.copyWith(color: AppColors.paperDim),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmClear(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear all drawings?'),
        content: const Text('Every saved drawing is removed from this device. You can undo this once.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep them'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final drawings = ref.read(drawingsProvider.notifier);
    drawings.softDeleteAll();
    ref.read(toastQueueProvider.notifier).success(
          'Drawings cleared',
          actionLabel: 'Undo',
          onAction: drawings.restoreAll,
        );
  }
}
