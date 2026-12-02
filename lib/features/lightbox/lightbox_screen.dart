import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_colors.dart';
import '../../core/state/guide_provider.dart';
import '../../shared/widgets/guide_art.dart';
import 'channel_lightbox_display.dart';
import 'lightbox_display_port.dart';

const lightboxGuideKey = ValueKey('lightbox-guide');
const lightboxExitKey = ValueKey('lightbox-exit');

/// Paper-tracing mode: the chosen outline fills the screen as dark ink on paper,
/// the display is held at full brightness and the device stays awake, so thin
/// paper can be laid over the screen and traced with the outline shining through
/// (D-071).
///
/// Nothing on the stage reacts to a touch, because a resting hand while paper is
/// on top would otherwise close the mode. Leaving takes a deliberate hold on the
/// exit button, and the system back gesture still works for anyone who expects
/// it.
///
/// Every size is a fraction of the space it gets, so the same screen holds on a
/// small phone, a tablet, and a phone turned sideways.
class LightboxScreen extends ConsumerStatefulWidget {
  const LightboxScreen({super.key});

  @override
  ConsumerState<LightboxScreen> createState() => _LightboxScreenState();
}

class _LightboxScreenState extends ConsumerState<LightboxScreen> {
  late final LightboxDisplayPort _display;
  bool _closed = false;

  @override
  void initState() {
    super.initState();
    _display = ref.read(lightboxDisplayProvider);
    unawaited(_open());
  }

  Future<void> _open() async {
    unawaited(SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky));
    await _display.enter();
    // The route can close before the platform answers. Restoring here rather
    // than relying on dispose's own call keeps the screen from staying bright
    // after it has gone.
    if (_closed) await _display.exit();
  }

  @override
  void dispose() {
    _closed = true;
    unawaited(_display.exit());
    // Back to the bars the rest of the app runs with.
    unawaited(SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final guide = ref.watch(traceGuideProvider);
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: AppColors.paper,
      body: Stack(
        children: [
          Positioned.fill(
            child: guide == null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      child: Text(
                        'Choose an outline first, then open paper mode.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyLarge?.copyWith(color: AppColors.paperDim),
                      ),
                    ),
                  )
                : GuideArt(key: lightboxGuideKey, guide: guide),
          ),
          Positioned(
            left: AppSpacing.md,
            right: AppSpacing.md,
            bottom: AppSpacing.md,
            child: SafeArea(
              top: false,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: IgnorePointer(
                      child: Text(
                        'Screen stays awake and bright. Lay paper on the screen and trace.',
                        style: theme.textTheme.bodySmall?.copyWith(color: AppColors.paperDim),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  const _HoldToExitButton(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The only control on the stage, and it needs a hold: a stray finger while
/// paper is over the screen cannot end the session, but a deliberate press can
/// (D-071).
class _HoldToExitButton extends StatelessWidget {
  const _HoldToExitButton();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: AppColors.charcoal,
      borderRadius: BorderRadius.circular(AppRadii.control),
      child: InkWell(
        key: lightboxExitKey,
        borderRadius: BorderRadius.circular(AppRadii.control),
        onLongPress: () {
          HapticFeedback.mediumImpact();
          Navigator.of(context).maybePop();
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.lock_open, size: 18, color: AppColors.paper),
              const SizedBox(width: AppSpacing.sm),
              Text(
                'Hold to exit',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.paper,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
