import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pencilpilot/core/drawings/drawing_store.dart';
import 'package:pencilpilot/core/models/guide_source.dart';
import 'package:pencilpilot/core/state/catalog_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// One launch: the stored drawings are read before the first frame, exactly as
/// `main` does, and handed to the provider.
Future<ProviderContainer> launch(DrawingStore store) async {
  final restored = await store.read();
  final container = ProviderContainer(
    overrides: [
      drawingStoreProvider.overrideWithValue(store),
      restoredDrawingsProvider.overrideWithValue(restored),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  test('a saved drawing survives a relaunch', () async {
    const store = PreferencesDrawingStore();
    final firstLaunch = await launch(store);

    final saved = firstLaunch.read(drawingsProvider.notifier).save(
          title: 'House plant',
          motif: GuideMotif.leaf,
        );
    await firstLaunch.read(drawingsProvider.notifier).saved;
    firstLaunch.dispose();

    final relaunch = await launch(store);
    final drawings = relaunch.read(drawingsProvider);

    expect(drawings, hasLength(1));
    expect(drawings.single.id, saved.id);
    expect(drawings.single.title, 'House plant');
    expect(drawings.single.motif, GuideMotif.leaf);
    expect(drawings.single.isDeleted, isFalse);
  });

  test('a delete and its undo both survive a relaunch', () async {
    const store = PreferencesDrawingStore();
    final firstLaunch = await launch(store);

    final saved = firstLaunch.read(drawingsProvider.notifier).save(title: 'Vase');
    firstLaunch.read(drawingsProvider.notifier).softDelete(saved.id);
    await firstLaunch.read(drawingsProvider.notifier).saved;
    firstLaunch.dispose();

    final afterDelete = await launch(store);
    expect(afterDelete.read(drawingsProvider).single.isDeleted, isTrue);

    afterDelete.read(drawingsProvider.notifier).restore(saved.id);
    await afterDelete.read(drawingsProvider.notifier).saved;
    afterDelete.dispose();

    final afterUndo = await launch(store);
    expect(afterUndo.read(drawingsProvider).single.isDeleted, isFalse);
  });

  test('new drawings continue past the ids the store returned', () async {
    const store = PreferencesDrawingStore();
    final firstLaunch = await launch(store);
    final first = firstLaunch.read(drawingsProvider.notifier).save(title: 'Rings');
    await firstLaunch.read(drawingsProvider.notifier).saved;
    firstLaunch.dispose();

    final relaunch = await launch(store);
    final second = relaunch.read(drawingsProvider.notifier).save(title: 'Arch');
    await relaunch.read(drawingsProvider.notifier).saved;

    expect(second.id, isNot(first.id));
    expect(relaunch.read(drawingsProvider).map((drawing) => drawing.title), <String>['Arch', 'Rings']);
  });

  test('an unreadable document is an empty library, not a crash', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'flutter.drawings.all': 'not json',
    });

    expect(await const PreferencesDrawingStore().read(), isEmpty);
  });

  test('a document from another version is left alone', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'flutter.drawings.all': '{"version": 99, "drawings": []}',
    });

    expect(await const PreferencesDrawingStore().read(), isEmpty);
  });
}
