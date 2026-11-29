import 'package:flutter/foundation.dart';

import '../errors/app_error_code.dart';

/// Every error shown to a user is logged with its code (spec Section 14). No
/// analytics tool is wired in v1: OD-4 is still open, so this stays local.
abstract final class AppLog {
  static void error(AppErrorCode code, {Object? cause, StackTrace? stackTrace, String? detail}) {
    final buffer = StringBuffer('[PencilPilot][${code.code}] ${code.definition.logDetail}');
    if (detail != null && detail.isNotEmpty) {
      buffer.write(' | detail=$detail');
    }
    if (cause != null) {
      buffer.write(' | cause=$cause');
    }
    debugPrint(buffer.toString());
    if (stackTrace != null && kDebugMode) {
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  static void info(String message) {
    debugPrint('[PencilPilot][info] $message');
  }
}
