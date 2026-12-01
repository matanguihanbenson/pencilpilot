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
///
/// The bar has no size of its own. It reads the width it is given and lays the
/// three controls on one row when they fit, stacking them when they do not, so
/// a tall phone gets a short bar under a large stage and a landscape phone or
/// an unfolded tablet gets a single row instead of a bar eating half the
/// height. The breakpoint is measured against the live constraints, which is
/// what makes a rotation or a fold change re-lay it out (D-047).
class TraceControls extends StatelessWidget {
  const TraceControls({super.key});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.charcoal,
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.card)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.md,
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              // A larger system text setting makes each control wider, so the
              // bar waits for more room before it goes on one row.
              final oneRow = constraints.maxWidth >=
                  AppBreakpoints.controlsRow * MediaQuery.textScalerOf(context).scale(1);

              if (oneRow) {
                return const Row(
                  children: [
                    _LockToggle(),
                    SizedBox(width: AppSpacing.sm),
                    _GridToggle(),
                    SizedBox(width: AppSpacing.md),
                    Expanded(child: _OpacityControl()),
                  ],
                );
              }

              return const Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // A wrap rather than a row, so the two toggles fall onto a
                  // second line instead of overflowing at a large text setting.
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [_LockToggle(), _GridToggle()],
                  ),
                  _OpacityControl(),
                ],
              );
            },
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
    final style = Theme.of(context).textTheme.bodyMedium;

    // The label and the value sit above the slider rather than beside it. A
    // slider needs a minimum width to stay usable, so putting both on its line
    // overflowed once the system text setting grew, and a slider given the
    // whole width keeps its track and thumb reachable on any screen.
    //
    // The header is a wrap rather than a row for the same reason: when the two
    // no longer fit side by side at a large text setting, the value drops to a
    // second line instead of overflowing or clipping.
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.md,
          children: [
            Text('Opacity', style: style, maxLines: 1, overflow: TextOverflow.ellipsis),
            _ReadoutSlot(
              style: style,
              child: Text(
                '${(opacity * 100).round()}%',
                style: style,
                textAlign: TextAlign.end,
                maxLines: 1,
              ),
            ),
          ],
        ),
        Slider(
          key: traceOpacitySliderKey,
          value: opacity,
          min: TraceSessionState.minOpacity,
          max: TraceSessionState.maxOpacity,
          semanticFormatterCallback: (value) => '${(value * 100).round()}%',
          onChanged: ref.read(traceSessionProvider.notifier).setOpacity,
        ),
      ],
    );
  }
}

/// Holds the space the widest value the readout can show needs, so the slider
/// does not shift as the number grows from one digit to three.
///
/// The width is measured from the same style and text scale the value is drawn
/// in rather than being a fixed pixel width, so a larger system text setting
/// gets a wider slot instead of a clipped percentage (D-047).
class _ReadoutSlot extends StatelessWidget {
  const _ReadoutSlot({required this.style, required this.child});

  final TextStyle? style;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final widest = '${(TraceSessionState.maxOpacity * 100).round()}%';
    final painter = TextPainter(
      text: TextSpan(text: widest, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final width = painter.width;
    painter.dispose();

    return SizedBox(width: width, child: child);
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
        // No icon size: it follows the theme and the system text setting, so
        // the button grows with the label beside it.
        icon: Icon(icon),
        label: Text(label),
        style: TextButton.styleFrom(
          foregroundColor: selected ? AppColors.amber : AppColors.paper,
          // A minimum tap target is an accessibility floor, not a layout size,
          // so it is the one fixed dimension this bar keeps.
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        ),
      ),
    );
  }
}
