import 'package:flutter/foundation.dart';

/// The closed catalogue from spec Section 14. A user-facing failure without a
/// code here does not ship: rules.md section 7 forbids generic failure text.
enum AppErrorCode {
  cameraUnavailable('PP-CAM-001'),
  cameraPermissionDenied('PP-CAM-002'),
  storageFull('PP-STOR-001'),
  imageUnsupported('PP-IMG-001'),
  conversionFailed('PP-IMG-002'),
  conversionNoDetail('PP-IMG-003'),
  packDownloadFailed('PP-PACK-001'),
  purchaseFailed('PP-BILL-001'),
  purchasePending('PP-BILL-002'),
  restoreFoundNothing('PP-BILL-003'),
  databaseMigrationFailed('PP-DB-001');

  const AppErrorCode(this.code);

  /// Stable identifier written to the log and shown alongside the message.
  final String code;
}

/// What the user is told (what happened, what it means, what to do) and what
/// the log keeps.
@immutable
class AppErrorDefinition {
  const AppErrorDefinition({
    required this.title,
    required this.whatHappened,
    required this.meaning,
    required this.action,
    required this.logDetail,
  });

  final String title;
  final String whatHappened;
  final String meaning;
  final String action;
  final String logDetail;
}

extension AppErrorCatalogue on AppErrorCode {
  AppErrorDefinition get definition => switch (this) {
        AppErrorCode.cameraUnavailable => const AppErrorDefinition(
            title: 'Camera unavailable',
            whatHappened: 'PencilPilot could not start the camera on this device.',
            meaning: 'The device reports no usable back camera, or another app is holding the camera open.',
            action: 'Close other apps that use the camera and try again, or open paper mode to trace '
                'with the outline on the screen.',
            logDetail: 'camera_start_failed: no camera reported, or camera busy',
          ),
        AppErrorCode.cameraPermissionDenied => const AppErrorDefinition(
            title: 'Camera access is off',
            whatHappened: 'PencilPilot needs the camera to show your paper under the picture.',
            meaning: 'Camera permission for PencilPilot is denied in the system settings.',
            action: 'Open system settings, allow Camera for PencilPilot, then try again. Paper mode '
                'traces from the screen and needs no camera.',
            logDetail: 'camera_permission_denied: permission not granted at session start',
          ),
        AppErrorCode.storageFull => const AppErrorDefinition(
            title: 'Storage is full',
            whatHappened: 'The drawing could not be saved because the device is out of space.',
            meaning: 'There is not enough free space for the page photo.',
            action: 'Delete drawings you no longer need from Recently deleted, or free space on the device, '
                'then save again.',
            logDetail: 'storage_full: write of page photo failed with no space',
          ),
        AppErrorCode.imageUnsupported => const AppErrorDefinition(
            title: 'That image cannot be opened',
            whatHappened: 'The file PencilPilot read is not an image format it supports.',
            meaning: 'The picker returned a corrupt or unsupported file.',
            action: 'Pick a different photo, or take a new one with the camera.',
            logDetail: 'image_unsupported: decode returned no bitmap',
          ),
        AppErrorCode.conversionFailed => const AppErrorDefinition(
            title: 'Outline could not be made',
            whatHappened: 'Conversion stopped before the outline was ready.',
            meaning: 'The image was too large, or the converter ran out of memory on this device.',
            action: 'Try a smaller photo or a lower Detail setting, then convert again.',
            logDetail: 'conversion_failed: pipeline threw or returned no output',
          ),
        AppErrorCode.conversionNoDetail => const AppErrorDefinition(
            title: 'Too little detail to trace',
            whatHappened: 'The outline came back almost empty.',
            meaning: 'The photo has few clear edges, for example a blank wall or a flat background.',
            action: 'Pick a photo with clear shapes and contrast, then convert again.',
            logDetail: 'conversion_no_detail: edge coverage below floor',
          ),
        AppErrorCode.packDownloadFailed => const AppErrorDefinition(
            title: 'Download did not finish',
            whatHappened: 'A template pack could not be downloaded.',
            meaning: 'The connection dropped, or the pack server did not answer.',
            action: 'Check your connection and retry. Templates already on the device keep working.',
            logDetail: 'pack_download_failed: request or verification failed, previous pack kept',
          ),
        AppErrorCode.purchaseFailed => const AppErrorDefinition(
            title: 'Purchase did not complete',
            whatHappened: 'Google Play reported that the purchase failed.',
            meaning: 'Play returned a failure before the purchase was confirmed, so nothing was unlocked.',
            action: 'Check your payment method in Play, then try again. Your free tier is unchanged.',
            logDetail: 'purchase_failed: store returned a failure result',
          ),
        AppErrorCode.purchasePending => const AppErrorDefinition(
            title: 'Purchase is pending',
            whatHappened: 'Google Play is still confirming the payment.',
            meaning: 'Some payment methods take time to clear before Play confirms the purchase.',
            action: 'Pro unlocks as soon as Play confirms. You can keep drawing on the free tier meanwhile.',
            logDetail: 'purchase_pending: store returned pending',
          ),
        AppErrorCode.restoreFoundNothing => const AppErrorDefinition(
            title: 'No purchase found',
            whatHappened: 'Google Play has no Pro purchase for the account signed in on this device.',
            meaning: 'The purchase may belong to a different Google account, or it was never completed.',
            action: 'Check which account is signed in to Play, then restore again.',
            logDetail: 'restore_nothing: no entitlement returned by Play',
          ),
        AppErrorCode.databaseMigrationFailed => const AppErrorDefinition(
            title: 'Library could not be opened',
            whatHappened: 'The local database did not upgrade to this version of the app.',
            meaning: 'A migration step failed, so records could not be read safely.',
            action: 'Restart the app. If it happens again, keep the app data in place and report the code '
                'shown here.',
            logDetail: 'database_migration_failed: migration step threw, data left untouched',
          ),
      };
}
