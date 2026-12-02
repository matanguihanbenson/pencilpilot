import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pencilpilot/core/models/user_preferences.dart';
import 'package:pencilpilot/core/state/user_preferences.dart';
import 'package:pencilpilot/core/storage/user_preferences_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/storage_fakes.dart';

/// One launch: the store is read before the first frame and handed to the
/// controller, exactly as `main` does.
Future<ProviderContainer> launch(UserPreferencesStore store) async {
  final restored = await store.read();
  final container = ProviderContainer(
    overrides: [
      userPreferencesStoreProvider.overrideWithValue(store),
      restoredUserPreferencesProvider.overrideWithValue(restored),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  test('a new install starts on the defaults', () async {
    final container = await launch(FakeUserPreferencesStore());

    expect(container.read(userPreferencesProvider).startWithGrid, isFalse);
    expect(container.read(userPreferencesProvider).defaultOpacity, 0.5);
  });

  test('the tracing settings survive a relaunch', () async {
    final store = FakeUserPreferencesStore();
    final firstLaunch = await launch(store);

    final controller = firstLaunch.read(userPreferencesProvider.notifier);
    controller.setStartWithGrid(true);
    controller.setDefaultOpacity(0.8);
    await controller.flush();
    firstLaunch.dispose();

    final relaunch = await launch(store);

    expect(relaunch.read(userPreferencesProvider).startWithGrid, isTrue);
    expect(relaunch.read(userPreferencesProvider).defaultOpacity, 0.8);
  });

  test('a stored opacity outside the range is clamped on the way in', () async {
    final container = await launch(
      FakeUserPreferencesStore()..stored = const UserPreferences(defaultOpacity: 5),
    );

    expect(
      container.read(userPreferencesProvider).defaultOpacity,
      UserPreferencesController.maxOpacity,
    );
  });

  test('the preferences store writes, reads and survives a corrupt value', () async {
    const store = PreferencesUserPreferencesStore();
    expect((await store.read()).defaultOpacity, 0.5);

    await store.write(const UserPreferences(defaultOpacity: 0.35, startWithGrid: true));
    final restored = await store.read();
    expect(restored.defaultOpacity, 0.35);
    expect(restored.startWithGrid, isTrue);

    SharedPreferences.setMockInitialValues(<String, Object>{
      'flutter.preferences.tracing': 'not json',
    });
    expect((await store.read()).startWithGrid, isFalse);
  });
}
