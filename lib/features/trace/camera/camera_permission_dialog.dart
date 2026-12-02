import 'package:flutter/material.dart';

import '../../../core/errors/app_error_code.dart';

/// The sentence shown before the system asks for the camera, because rules.md
/// section 8 asks for an explanation in context before the ask. The wording is
/// the catalogue's own sentence for [AppErrorCode.cameraPermissionDenied], so
/// the reason the app needs the camera has one source and the final permission
/// copy still belongs to riv (OD-9).
Future<bool> askForCameraAccess(BuildContext context) async {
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
          child: const Text('Continue'),
        ),
      ],
    ),
  );
  return allowed ?? false;
}
