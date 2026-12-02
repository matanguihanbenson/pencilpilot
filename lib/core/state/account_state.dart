import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/account.dart';

/// The whole account surface the app can be in: a guest, or a signed-in
/// account. Guests are the default and never have to sign in to draw (D-073).
@immutable
class AccountState {
  const AccountState({this.account});

  final Account? account;

  bool get isSignedIn => account != null;
}

final accountProvider =
    NotifierProvider<AccountController, AccountState>(AccountController.new);

/// The one writer for the signed-in account.
///
/// The session is held in memory, as drawings and preferences are, because the
/// store and the account service are still open decisions (D-031, OD-13). When
/// the service lands, this controller becomes the repository's front end and
/// the screens do not change. Signing out never touches drawings: they are the
/// user's and stay on the device either way.
class AccountController extends Notifier<AccountState> {
  /// Deliberately plain: an address has one `@`, a dot after it and no spaces.
  /// The account service is the real check once it exists, and this only stops
  /// an obviously wrong address from becoming a profile.
  static final _emailShape = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  @override
  AccountState build() => const AccountState();

  static bool isValidEmail(String value) => _emailShape.hasMatch(value.trim());

  /// Signs in, or creates the account for this address: one action, because
  /// asking a guest to know whether they already have an account is a question
  /// the account service answers, not the user (D-073).
  ///
  /// Returns null for an address that cannot be one, so the sheet can explain
  /// the field instead of creating a profile nobody can be reached at.
  Account? signInWithEmail(String email) {
    final address = email.trim().toLowerCase();
    if (!isValidEmail(address)) return null;

    final account = Account(
      id: 'account-$address',
      email: address,
      displayName: _displayName(address),
      method: AccountMethod.email,
    );
    state = AccountState(account: account);
    return account;
  }

  void signOut() => state = const AccountState();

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
