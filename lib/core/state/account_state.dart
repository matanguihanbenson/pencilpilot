import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../account/account_store.dart';
import '../models/account.dart';

/// The whole account surface the app can be in: a guest, a signed-in account,
/// or the moment before the stored session has been read (D-073, D-076).
@immutable
class AccountState {
  const AccountState({this.account, this.restoring = false});

  final Account? account;

  /// True only while the stored session is being read, which is the first frame
  /// of a launch. Screens wait for it instead of flashing the guest placeholder
  /// at a user who is signed in.
  final bool restoring;

  bool get isSignedIn => account != null;
}

final accountProvider =
    NotifierProvider<AccountController, AccountState>(AccountController.new);

/// The one writer for the signed-in account, and the one reader of the stored
/// session.
///
/// The session is the account's name and address, kept locally so a relaunch
/// lands on the profile the user signed in with (D-076). Drawings never move
/// with it: signing out leaves every drawing on the device.
class AccountController extends Notifier<AccountState> {
  /// Deliberately plain: an address has one `@`, a dot after it and no spaces.
  /// The account service is the real check once it exists, and this only stops
  /// an obviously wrong address from becoming a profile.
  static final _emailShape = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  late Future<void> _restoring;

  /// Set once the user signs in or out, so a read that finishes later cannot
  /// put the old session back.
  bool _userChanged = false;

  /// A gate can wait for the stored session before it decides anything, so a tap
  /// on the first frame cannot open the sign-in sheet for a signed-in user.
  Future<void> get restored => _restoring;

  @override
  AccountState build() {
    _restoring = _restore();
    return const AccountState(restoring: true);
  }

  static bool isValidEmail(String value) => _emailShape.hasMatch(value.trim());

  Future<void> _restore() async {
    final account = await ref.read(accountStoreProvider).read();
    if (_userChanged) return;
    state = AccountState(account: account);
  }

  /// Signs in, or creates the account for this address: one action, because
  /// asking a guest to know whether they already have an account is a question
  /// the account service answers, not the user (D-073).
  ///
  /// Returns null for an address that cannot be one, so the sheet can explain
  /// the field instead of creating a profile nobody can be reached at.
  Future<Account?> signInWithEmail(String email) async {
    final address = email.trim().toLowerCase();
    if (!isValidEmail(address)) return null;

    _userChanged = true;
    final account = Account(
      id: 'account-$address',
      email: address,
      displayName: _displayName(address),
      method: AccountMethod.email,
    );

    // Kept before the screen shows it, so a profile that appears is one the next
    // launch can find.
    await ref.read(accountStoreProvider).write(account);
    state = AccountState(account: account);
    return account;
  }

  Future<void> signOut() async {
    _userChanged = true;
    await ref.read(accountStoreProvider).clear();
    state = const AccountState();
  }

  /// `riv.draws@example.com` becomes `Riv Draws`, which is a friendlier profile
  /// heading than the raw address and needs nothing typed twice.
  String _displayName(String email) {
    final local = email.split('@').first;
    final words = local.split(RegExp(r'[._\-+]')).where((word) => word.isNotEmpty);
    if (words.isEmpty) return email;

    return words
        .map((word) => word.length == 1 ? word.toUpperCase() : '${word[0].toUpperCase()}${word.substring(1)}')
        .join(' ');
  }
}
