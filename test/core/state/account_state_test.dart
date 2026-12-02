import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pencilpilot/core/models/account.dart';
import 'package:pencilpilot/core/state/account_state.dart';

void main() {
  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer();
    addTearDown(container.dispose);
  });

  AccountController controller() => container.read(accountProvider.notifier);

  test('a new session is a guest', () {
    expect(container.read(accountProvider).isSignedIn, isFalse);
    expect(container.read(accountProvider).account, isNull);
  });

  test('an email signs in and becomes a readable profile', () {
    final account = controller().signInWithEmail('  Riv.Draws@Example.com ');

    expect(account, isNotNull);
    expect(account!.email, 'riv.draws@example.com');
    expect(account.displayName, 'Riv Draws');
    expect(account.initial, 'R');
    expect(account.method, AccountMethod.email);
    expect(container.read(accountProvider).isSignedIn, isTrue);
  });

  test('an address that cannot be one is refused and the guest stays a guest', () {
    expect(AccountController.isValidEmail('nope'), isFalse);
    expect(AccountController.isValidEmail('riv@example'), isFalse);
    expect(AccountController.isValidEmail('riv@example.com'), isTrue);

    expect(controller().signInWithEmail('nope'), isNull);
    expect(container.read(accountProvider).isSignedIn, isFalse);
  });

  test('signing out returns to guest without touching anything else', () {
    controller().signInWithEmail('riv@example.com');
    controller().signOut();

    expect(container.read(accountProvider).account, isNull);
    expect(container.read(accountProvider).isSignedIn, isFalse);
  });
}
