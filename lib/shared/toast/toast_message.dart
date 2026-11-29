import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

enum ToastKind { success, error, info }

/// One piece of feedback from a mutation. Deleting always offers Undo, so the
/// action pair is part of the model rather than a special case in the UI.
@immutable
class ToastMessage {
  const ToastMessage({
    required this.id,
    required this.message,
    required this.kind,
    this.actionLabel,
    this.onAction,
  });

  final String id;
  final String message;
  final ToastKind kind;
  final String? actionLabel;
  final VoidCallback? onAction;

  bool get hasAction => actionLabel != null && onAction != null;
}
