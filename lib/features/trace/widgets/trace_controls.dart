import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../state/trace_session_controller.dart';
import '../state/trace_session_state.dart';

const traceLockToggleKey = ValueKey('trace-lock-toggle');
const traceGridToggleKey = ValueKey('trace-grid-toggle');
const traceOpacitySliderKey = ValueKey('trace-opacity-slider');

/// The controls under the trace stage: lock, grid, opacity.
///
/// They forward to the controller and keep nothing of their own, which is what
/// lets the camera preview arrive below without any of these changing. Each
/// control watches only its own slice of the session, so a grid toggle does not
/// rebuild the slider and dragging the slider does not rebuild the toggles.
///
/// Lock is the control that makes tracing possible: once the outline sits where
/// the drawing needs it, it must not shift when a finger rests on the phone.
class TraceControls extends StatelessWidget {
  const TraceControls({super.key});

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.charcoal,
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.card)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.md,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  _LockToggle(),
                  SizedBox(width: AppSpacing.sm),
                  _GridToggle(),
                ],
              ),
              _OpacityControl(),
            ],
          ),
        ),
      ),
    );
  }
}

class _LockToggle extends ConsumerWidget {
  const _LockToggle();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locked = ref.watch(traceSessionProvider.select((session) => session.locked));

    return _ToggleButton(
      key: traceLockToggleKey,
      icon: locked ? Icons.lock : Icons.lock_open,
      label: 'Lock',
      selected: locked,
      onPressed: ref.read(traceSessionProvider.notifier).toggleLock,
    );
  }
}

class _GridToggle extends ConsumerWidget {
  const _GridToggle();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final showGrid = ref.watch(traceSessionProvider.select((session) => session.showGrid));

    return _ToggleButton(
      key: traceGridToggleKey,
      icon: showGrid ? Icons.grid_on : Icons.grid_off,
      label: 'Grid',
      selected: showGrid,
      onPressed: ref.read(traceSessionProvider.notifier).toggleGrid,
    );
  }
}

class _OpacityControl extends ConsumerWidget {
  const _OpacityControl();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final opacity = ref.watch(traceSessionProvider.select((session) => session.opacity));

    return Row(
      children: [
        Text('Opacity', style: Theme.of(context).textTheme.bodyMedium),
        Expanded(
          child: Slider(
            key: traceOpacitySliderKey,
            value: opacity,
            min: TraceSessionState.minOpacity,
            max: TraceSessionState.maxOpacity,
            semanticFormatterCallback: (value) => '${(value * 100).round()}%',
            onChanged: ref.read(traceSessionProvider.notifier).setOpacity,
          ),
        ),
        SizedBox(
          width: AppSizes.opacityReadout,
          child: Text(
            '${(opacity * 100).round()}%',
            textAlign: TextAlign.end,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      ],
    );
  }
}

/// A control whose state is readable without relying on colour: the icon itself
/// changes, and the state is announced to a screen reader as toggled.
class _ToggleButton extends StatelessWidget {
  const _ToggleButton({
    super.key,
    required this.icon,
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      toggled: selected,
      child: TextButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 20),
        label: Text(label),
        style: TextButton.styleFrom(
          foregroundColor: selected ? AppColors.amber : AppColors.paper,
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        ),
      ),
    );
  }
}
