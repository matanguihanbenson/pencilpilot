import 'package:flutter/material.dart';

import '../../../core/errors/app_error_code.dart';

/// The sentence shown before the system asks for the camera, because rules.md
/// section 8 asks for an explanation in context before the ask. The wording is
/// the catalogue's own sentence for [AppErrorCode.cameraPermissionDenied], so
/// the reason the app needs the camera has one source and the final permission
/// copy still belongs to riv (OD-9).
///
/// Shown only when the permission is missing, never when it is already granted.
/// When the platform has blocked the ask, the only way forward is the system
/// settings, so the button says so instead of promising a prompt that cannot
/// appear (D-065).
Future<bool> askForCameraAccess(BuildContext context, {bool blocked = false}) async {
  final statement = AppErrorCode.cameraPermissionDenied.definition;
  final allowed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      content: Text(statement.whatHappened),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Not now'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(blocked ? 'Open settings' : 'Continue'),
        ),
      ],
    ),
  );
  return allowed ?? false;
}
