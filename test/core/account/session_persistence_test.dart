import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pencilpilot/core/account/account_store.dart';
import 'package:pencilpilot/core/models/account.dart';
import 'package:pencilpilot/core/state/account_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/account_fakes.dart';

/// Builds one app session over a given store, which is what a launch and a
/// relaunch are from the account's point of view.
Future<ProviderContainer> launch(AccountStore store) async {
  final container = ProviderContainer(
    overrides: <Override>[accountStoreProvider.overrideWithValue(store)],
  );
  addTearDown(container.dispose);
  await container.read(accountProvider.notifier).restored;
  return container;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a signed-in account survives a relaunch', () async {
    final store = FakeAccountStore();

    final firstLaunch = await launch(store);
    await firstLaunch.read(accountProvider.notifier).signInWithEmail('riv.draws@example.com');
    firstLaunch.dispose();

    final relaunch = await launch(store);

    expect(relaunch.read(accountProvider).isSignedIn, isTrue);
    expect(relaunch.read(accountProvider).account?.email, 'riv.draws@example.com');
    expect(relaunch.read(accountProvider).account?.displayName, 'Riv Draws');
    expect(relaunch.read(accountProvider).restoring, isFalse);
  });

  test('signing out before a relaunch leaves a guest', () async {
    final store = FakeAccountStore(signedInAccount);
    final firstLaunch = await launch(store);
    await firstLaunch.read(accountProvider.notifier).signOut();
    firstLaunch.dispose();

    final relaunch = await launch(store);

    expect(relaunch.read(accountProvider).isSignedIn, isFalse);
  });

  test('the preferences store writes, reads and clears the session', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    const store = PreferencesAccountStore();

    expect(await store.read(), isNull);

    await store.write(signedInAccount);
    final restored = await store.read();

    expect(restored, isNotNull);
    expect(restored!.email, 'riv.draws@example.com');
    expect(restored.displayName, 'Riv Draws');
    expect(restored.method, AccountMethod.email);

    await store.clear();
    expect(await store.read(), isNull);
  });

  test('a corrupt stored record is a guest, not a crash', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'flutter.account.session': 'not json',
    });
    const store = PreferencesAccountStore();

    expect(await store.read(), isNull);
  });
}
