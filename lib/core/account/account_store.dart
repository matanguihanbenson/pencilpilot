import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/account.dart';

/// Where the signed-in account is kept between launches (D-076). The session is
/// the account's own name and address, nothing secret: there is no password and
/// no token until the account service exists (OD-13).
abstract interface class AccountStore {
  Future<Account?> read();

  Future<void> write(Account account);

  Future<void> clear();
}

/// Overridden with a fake in tests.
final accountStoreProvider = Provider<AccountStore>((ref) => const PreferencesAccountStore());

/// The one adapter over the platform's preferences. The record is a small JSON
/// string, so a future account service swaps this file without a migration of
/// the profile screens.
class PreferencesAccountStore implements AccountStore {
  const PreferencesAccountStore();

  static const _key = 'account.session';

  Future<SharedPreferences?> _preferences() async {
    try {
      return await SharedPreferences.getInstance();
    } catch (_) {
      // A target without the preferences plugin (web, a widget test) simply has
      // no stored session; drawing never depends on one.
      return null;
    }
  }

  @override
  Future<Account?> read() async {
    final preferences = await _preferences();
    if (preferences == null) return null;
    final raw = preferences.getString(_key);
    if (raw == null) return null;

    try {
      return Account.tryFromJson(jsonDecode(raw));
    } on FormatException {
      // A half-written or older record is not an account. Drop it rather than
      // crash a launch on a value the user cannot fix.
      await preferences.remove(_key);
      return null;
    }
  }

  @override
  Future<void> write(Account account) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_key, jsonEncode(account.toJson()));
  }

  @override
  Future<void> clear() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_key);
  }
}
