import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/router.dart';
import '../../app/theme/app_colors.dart';
import '../../core/models/guide_source.dart';
import '../../core/state/guide_provider.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/guide_art.dart';
import 'outline_converter.dart';
import 'outline_state.dart';

const outlinePickKey = ValueKey('outline-pick-photo');
const outlineConvertKey = ValueKey('outline-convert');
const outlineUseGuideKey = ValueKey('outline-use-guide');
const outlineImageKey = ValueKey('outline-image');
const outlineSurfaceKey = ValueKey('outline-surface');
const outlineClearKey = ValueKey('outline-clear-photo');
const outlineDetailKey = ValueKey('outline-detail');
const outlineThicknessKey = ValueKey('outline-thickness');
const outlinePaperKey = ValueKey('outline-paper');

/// Photo to sketch, on the device: choose a photo, pick how much detail to keep,
/// convert it to ink lines, then trace over it. The conversion never leaves the
/// phone and nothing is stored until the user saves a drawing (D-006).
class OutlineStudioScreen extends ConsumerWidget {
  const OutlineStudioScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final state = ref.watch(outlineControllerProvider);
    final controller = ref.read(outlineControllerProvider.notifier);
    final failure = state.failure;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Outline Studio', maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      body: Column(
        children: [
          Expanded(
            child: state.hasContent
                ? Stack(
                    fit: StackFit.expand,
                    children: [
                      ColoredBox(
                        key: outlineSurfaceKey,
                        // A converted outline is dark ink on a transparent
                        // page, so it sits on the paper it will be traced
                        // onto, as it does on the trace stage. A raw photo
                        // needs no sheet of its own.
                        color: state.hasOutline ? AppColors.paper : AppColors.charcoalRaised,
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          // The shared guide widget owns how a photo is
                          // decoded and drawn, so the studio cannot drift
                          // from the trace stage.
                          child: Center(
                            child: GuideArt(
                              key: outlineImageKey,
                              guide: GuideSource.photo(
                                title: 'Photo guide',
                                imageBytes: state.outline ?? state.photo!,
                              ),
                            ),
                          ),
                        ),
                      ),
                      // Removing the photo is the only way back to the empty
                      // state, so it sits on the photo itself rather than in
                      // the bar of actions (D-065).
                      Positioned(
                        top: AppSpacing.md,
                        right: AppSpacing.md,
                        child: IconButton.filledTonal(
                          key: outlineClearKey,
                          tooltip: 'Remove photo',
                          onPressed: state.busy ? null : controller.clearPhoto,
                          icon: const Icon(Icons.close),
                        ),
                      ),
                      if (state.busy)
                        const ColoredBox(
                          color: Color(0x99000000),
                          child: Center(child: CircularProgressIndicator()),
                        ),
                    ],
                  )
                : EmptyState(
                    icon: Icons.image_outlined,
                    title: 'No photo yet',
                    message:
                        'Choose a photo and PencilPilot turns its edges into a line guide you can trace.',
                    action: FilledButton.icon(
                      key: outlinePickKey,
                      onPressed: controller.pickPhoto,
                      icon: const Icon(Icons.photo_library_outlined),
                      label: const Text('Choose photo'),
                    ),
                  ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text('Detail', style: theme.textTheme.bodyLarge),
                      ),
                      Text(
                        state.outline == null ? state.detail.toStringAsFixed(1) : '${(state.detail * 100).round()}%',
                        style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.paperDim),
                      ),
                    ],
                  ),
                  Slider(
                    key: outlineDetailKey,
                    value: state.detail,
                    min: OutlineController.minDetail,
                    max: OutlineController.maxDetail,
                    onChanged: controller.setDetail,
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Text('Thickness', style: theme.textTheme.bodyLarge),
                      ),
                      Text(
                        state.thickness.toStringAsFixed(1),
                        style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.paperDim),
                      ),
                    ],
                  ),
                  // Thin to thick, and the preview follows the slider once an
                  // outline exists, so the sketch is chosen before tracing.
                  Slider(
                    key: outlineThicknessKey,
                    value: state.thickness,
                    min: minOutlineThickness,
                    max: maxOutlineThickness,
                    divisions: 6,
                    onChanged: controller.setThickness,
                  ),
                  if (failure != null) ...[
                    Text(
                      '${failure.definition.title} (${failure.code.code})',
                      style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.danger),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      failure.definition.action,
                      style: theme.textTheme.bodySmall?.copyWith(color: AppColors.paperDim),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                  Wrap(
                    spacing: AppSpacing.md,
                    runSpacing: AppSpacing.md,
                    alignment: WrapAlignment.center,
                    children: [
                      // The empty state already carries the pick action, so this
                      // one only appears once there is a photo to replace.
                      if (state.hasContent)
                        OutlinedButton.icon(
                          onPressed: state.busy ? null : controller.pickPhoto,
                          icon: const Icon(Icons.photo_library_outlined),
                          label: const Text('Choose photo'),
                        ),
                      FilledButton(
                        key: outlineConvertKey,
                        onPressed: state.hasPhoto && !state.busy ? controller.convert : null,
                        child: Text(state.hasOutline ? 'Convert again' : 'Convert to outline'),
                      ),
                      FilledButton.tonal(
                        key: outlineUseGuideKey,
                        onPressed: state.hasOutline ? () => _useAsGuide(context, ref, state) : null,
                        child: const Text('Use as guide'),
                      ),
                      // The other way to trace the same outline: on paper, with
                      // the screen as the lightbox (D-071).
                      OutlinedButton.icon(
                        key: outlinePaperKey,
                        onPressed: state.hasOutline ? () => _traceOnPaper(context, ref, state) : null,
                        icon: const Icon(Icons.light_mode_outlined),
                        label: const Text('Trace on paper'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _useAsGuide(BuildContext context, WidgetRef ref, OutlineState state) {
    final outline = state.outline;
    if (outline == null) return;

    ref.read(traceGuideProvider.notifier).show(
          GuideSource.photo(title: 'Photo guide', imageBytes: outline),
        );
    Navigator.of(context).pushNamed(AppRoutes.traceSession);
  }

  /// Hands the same outline to paper mode, where the screen shows it at full
  /// brightness to trace through thin paper (D-071).
  void _traceOnPaper(BuildContext context, WidgetRef ref, OutlineState state) {
    final outline = state.outline;
    if (outline == null) return;

    ref.read(traceGuideProvider.notifier).show(
          GuideSource.photo(title: 'Photo guide', imageBytes: outline),
        );
    Navigator.of(context).pushNamed(AppRoutes.lightbox);
  }
}
