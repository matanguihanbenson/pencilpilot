import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_colors.dart';
import 'toast_message.dart';

/// The one toast system (rules.md section 9). Features never build their own
/// feedback UI and no mutation is allowed to be silent.
final toastQueueProvider = NotifierProvider<ToastQueue, List<ToastMessage>>(ToastQueue.new);

class ToastQueue extends Notifier<List<ToastMessage>> {
  static const _maxVisible = 3;

  final Map<String, Timer> _timers = <String, Timer>{};
  int _sequence = 0;

  @override
  List<ToastMessage> build() {
    ref.onDispose(() {
      for (final timer in _timers.values) {
        timer.cancel();
      }
      _timers.clear();
    });
    return const <ToastMessage>[];
  }

  void success(String message, {String? actionLabel, VoidCallback? onAction}) {
    _enqueue(
      message: message,
      kind: ToastKind.success,
      actionLabel: actionLabel,
      onAction: onAction,
    );
  }

  void error(String message, {String? actionLabel, VoidCallback? onAction}) {
    _enqueue(
      message: message,
      kind: ToastKind.error,
      actionLabel: actionLabel,
      onAction: onAction,
    );
  }

  void info(String message, {String? actionLabel, VoidCallback? onAction}) {
    _enqueue(
      message: message,
      kind: ToastKind.info,
      actionLabel: actionLabel,
      onAction: onAction,
    );
  }

  void dismiss(String id) {
    _timers.remove(id)?.cancel();
    state = state.where((toast) => toast.id != id).toList(growable: false);
  }

  /// Runs the toast's action (Undo) and closes it.
  void runAction(String id) {
    final matches = state.where((toast) => toast.id == id);
    if (matches.isEmpty) return;
    final toast = matches.first;
    dismiss(id);
    toast.onAction?.call();
  }

  void clear() {
    for (final timer in _timers.values) {
      timer.cancel();
    }
    _timers.clear();
    state = const <ToastMessage>[];
  }

  void _enqueue({
    required String message,
    required ToastKind kind,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final toast = ToastMessage(
      id: 'toast-${_sequence++}',
      message: message,
      kind: kind,
      actionLabel: actionLabel,
      onAction: onAction,
    );

    final next = <ToastMessage>[...state, toast];
    while (next.length > _maxVisible) {
      final dropped = next.removeAt(0);
      _timers.remove(dropped.id)?.cancel();
    }
    state = List<ToastMessage>.unmodifiable(next);

    final duration =
        kind == ToastKind.error ? AppDurations.toastVisibleError : AppDurations.toastVisible;
    _timers[toast.id] = Timer(duration, () => dismiss(toast.id));
  }
}
