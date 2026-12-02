import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pencilpilot/core/account/account_store.dart';
import 'package:pencilpilot/core/models/account.dart';
import 'package:pencilpilot/core/state/account_state.dart';

import '../../support/account_fakes.dart';

void main() {
  late FakeAccountStore store;
  late ProviderContainer container;

  setUp(() {
    store = FakeAccountStore();
    container = ProviderContainer(
      overrides: [accountStoreProvider.overrideWithValue(store)],
    );
    addTearDown(container.dispose);
  });

  AccountController controller() => container.read(accountProvider.notifier);

  test('a new session with nothing stored is a guest', () async {
    await controller().restored;

    expect(container.read(accountProvider).isSignedIn, isFalse);
    expect(container.read(accountProvider).account, isNull);
    expect(container.read(accountProvider).restoring, isFalse);
  });

  test('an email signs in, becomes a readable profile and is stored', () async {
    final account = await controller().signInWithEmail('  Riv.Draws@Example.com ');

    expect(account, isNotNull);
    expect(account!.email, 'riv.draws@example.com');
    expect(account.displayName, 'Riv Draws');
    expect(account.initial, 'R');
    expect(account.method, AccountMethod.email);
    expect(container.read(accountProvider).isSignedIn, isTrue);
    expect(store.account?.email, 'riv.draws@example.com');
    expect(store.writes, 1);
  });

  test('an address that cannot be one is refused and nothing is stored', () async {
    expect(AccountController.isValidEmail('nope'), isFalse);
    expect(AccountController.isValidEmail('riv@example'), isFalse);
    expect(AccountController.isValidEmail('riv@example.com'), isTrue);

    expect(await controller().signInWithEmail('nope'), isNull);
    expect(container.read(accountProvider).isSignedIn, isFalse);
    expect(store.writes, 0);
  });

  test('signing out returns to guest and clears the stored session', () async {
    await controller().signInWithEmail('riv@example.com');
    await controller().signOut();

    expect(container.read(accountProvider).account, isNull);
    expect(container.read(accountProvider).isSignedIn, isFalse);
    expect(store.account, isNull);
    expect(store.clears, 1);
  });

  test('a stored session is restored before the first screen can ask', () async {
    final loaded = ProviderContainer(
      overrides: [
        accountStoreProvider.overrideWithValue(FakeAccountStore(signedInAccount)),
      ],
    );
    addTearDown(loaded.dispose);

    expect(loaded.read(accountProvider).restoring, isTrue);
    await loaded.read(accountProvider.notifier).restored;

    expect(loaded.read(accountProvider).isSignedIn, isTrue);
    expect(loaded.read(accountProvider).account?.email, 'riv.draws@example.com');
  });
}
