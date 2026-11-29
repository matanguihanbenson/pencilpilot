import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_colors.dart';
import 'toast_message.dart';
import 'toast_queue.dart';

/// Mounted once, above the navigator, so a toast survives a route change and no
/// feature has to own feedback UI.
class ToastHost extends ConsumerWidget {
  const ToastHost({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final toasts = ref.watch(toastQueueProvider);

    return Stack(
      children: [
        child,
        if (toasts.isNotEmpty)
          Positioned(
            left: AppSpacing.lg,
            right: AppSpacing.lg,
            bottom: 0,
            child: SafeArea(
              top: false,
              minimum: const EdgeInsets.only(bottom: AppSpacing.xl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final toast in toasts)
                    Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.sm),
                      child: _ToastCard(toast: toast),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _ToastCard extends ConsumerWidget {
  const _ToastCard({required this.toast});

  final ToastMessage toast;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final queue = ref.read(toastQueueProvider.notifier);
    final accent = toast.kind == ToastKind.error ? AppColors.danger : AppColors.success;
    final icon = toast.kind == ToastKind.error ? Icons.error_outline : Icons.check_circle_outline;

    return Semantics(
      liveRegion: true,
      container: true,
      child: Material(
        color: AppColors.paper,
        elevation: 6,
        shadowColor: Colors.black54,
        borderRadius: BorderRadius.circular(AppRadii.control),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.sm, AppSpacing.sm),
          child: Row(
            children: [
              Icon(icon, color: accent, size: 20),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  toast.message,
                  style: const TextStyle(fontFamily: 'Inter', color: AppColors.ink, fontSize: 14),
                ),
              ),
              if (toast.hasAction)
                TextButton(
                  onPressed: () => queue.runAction(toast.id),
                  child: Text(toast.actionLabel!),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
