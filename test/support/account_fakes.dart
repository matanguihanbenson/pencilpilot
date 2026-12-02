import 'package:flutter_riverpod/misc.dart';
import 'package:pencilpilot/core/account/account_store.dart';
import 'package:pencilpilot/core/models/account.dart';
import 'package:pencilpilot/core/state/account_state.dart';

const signedInAccount = Account(
  id: 'account-riv.draws@example.com',
  email: 'riv.draws@example.com',
  displayName: 'Riv Draws',
  method: AccountMethod.email,
);

/// An in-memory session store: what a relaunch would find on the device, with
/// nothing touching a platform channel.
class FakeAccountStore implements AccountStore {
  FakeAccountStore([this.account]);

  Account? account;
  int writes = 0;
  int clears = 0;

  @override
  Future<Account?> read() async => account;

  @override
  Future<void> write(Account value) async {
    account = value;
    writes++;
  }

  @override
  Future<void> clear() async {
    account = null;
    clears++;
  }
}

/// Every widget test gets an empty session unless it says otherwise, so no
/// screen test depends on the preferences plugin.
Override emptyAccountStoreOverride() =>
    accountStoreProvider.overrideWithValue(FakeAccountStore());

/// Starts a test already signed in, without going through the sheet.
class _SignedInAccount extends AccountController {
  _SignedInAccount(this.account);

  final Account account;

  @override
  AccountState build() => AccountState(account: account);
}

Override signedInOverride([Account account = signedInAccount]) =>
    accountProvider.overrideWith(() => _SignedInAccount(account));
