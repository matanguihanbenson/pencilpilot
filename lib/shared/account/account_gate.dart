import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/account.dart';
import '../../core/state/account_state.dart';
import 'sign_in_sheet.dart';

/// The two moments that need an account: cloud backup and a subscription
/// (D-075). A screen calls this before it continues, so a guest can always back
/// out and keep working locally.
///
/// A launch that has not finished reading the stored session waits here, so a
/// signed-in user is never asked to sign in again because a tap beat a read
/// (D-076).
///
/// Returns true when an account is signed in (either already or after the
/// sheet), false when the guest closed the sheet.
Future<bool> requireAccount(
  BuildContext context,
  WidgetRef ref, {
  required String reason,
}) async {
  if (ref.read(accountProvider).restoring) {
    await ref.read(accountProvider.notifier).restored;
  }
  if (ref.read(accountProvider).isSignedIn) return true;
  if (!context.mounted) return false;

  final Account? account = await openSignInSheet(context, reason: reason);
  return account != null;
}
