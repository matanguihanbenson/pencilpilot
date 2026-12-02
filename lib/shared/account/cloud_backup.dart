import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../toast/toast_queue.dart';
import 'account_gate.dart';

/// Cloud backup is one gate shared by the library, the gallery and the profile,
/// so the three cannot disagree about when an account is asked for (D-075).
///
/// The backup itself is not wired to a service yet (OD-13): the gate and the
/// signed-in path exist, and the message says plainly what happens next instead
/// of pretending drawings moved.
Future<void> requestCloudBackup(BuildContext context, WidgetRef ref) async {
  final signedIn = await requireAccount(
    context,
    ref,
    reason: 'to back up your drawings to the cloud',
  );
  if (!signedIn || !context.mounted) return;

  ref.read(toastQueueProvider.notifier).success(
        'You are signed in. Cloud backup opens when the account service is connected.',
      );
}
