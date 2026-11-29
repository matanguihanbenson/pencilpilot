import 'package:flutter/foundation.dart';

import 'app_error_code.dart';

/// A failure that already knows its catalogue entry. Features throw this instead
/// of bare exceptions so the UI can never fall back to generic text.
@immutable
class AppFailure implements Exception {
  const AppFailure(this.code, {this.cause, this.detail});

  final AppErrorCode code;
  final Object? cause;

  /// Extra context for the log only, never shown verbatim to the user.
  final String? detail;

  AppErrorDefinition get definition => code.definition;

  @override
  String toString() => 'AppFailure(${code.code})${detail == null ? '' : ': $detail'}';
}
