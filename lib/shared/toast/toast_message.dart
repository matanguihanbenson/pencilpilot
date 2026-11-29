import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Spec Section 8 promises a success or an error toast for every mutation, so
/// those are the only kinds. A neutral kind returns only if a screen needs one.
enum ToastKind { success, error }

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
