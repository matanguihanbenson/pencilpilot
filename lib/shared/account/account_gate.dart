import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/account.dart';
import '../../core/state/account_state.dart';
import 'sign_in_sheet.dart';

/// The two moments that need an account: cloud backup and a subscription
/// (D-075). A screen calls this before it continues, so a guest can always back
/// out and keep working locally.
///
/// Returns true when an account is signed in (either already or after the
/// sheet), false when the guest closed the sheet.
Future<bool> requireAccount(
  BuildContext context,
  WidgetRef ref, {
  required String reason,
}) async {
  if (ref.read(accountProvider).isSignedIn) return true;

  final Account? account = await openSignInSheet(context, reason: reason);
  return account != null;
}
