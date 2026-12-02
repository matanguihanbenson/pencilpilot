import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pencilpilot/core/state/catalog_state.dart';
import 'package:pencilpilot/core/state/user_preferences.dart';
import 'package:pencilpilot/features/settings/settings_screen.dart';
import 'package:pencilpilot/shared/toast/toast_queue.dart';

import '../../support/screen_harness.dart';

void main() {
  testWidgets('the grid switch and the opacity slider change local settings', (tester) async {
    final ref = await pumpScreen(tester, const SettingsScreen());

    expect(ref.read(userPreferencesProvider).startWithGrid, isFalse);
    await tester.tap(find.byKey(settingsStartWithGridKey));
    await tester.pumpAndSettle();
    expect(ref.read(userPreferencesProvider).startWithGrid, isTrue);

    await tester.drag(find.byKey(settingsOpacitySliderKey), const Offset(1000, 0));
    await tester.pumpAndSettle();
    expect(ref.read(userPreferencesProvider).defaultOpacity, 1.0);
    expect(
      ref.read(userPreferencesProvider).defaultOpacity,
      lessThanOrEqualTo(UserPreferencesController.maxOpacity),
    );
  });

  testWidgets('restore purchases is present but cannot run yet', (tester) async {
    await pumpScreen(tester, const SettingsScreen());

    final restore = tester.widget<ListTile>(find.byKey(settingsRestorePurchasesKey));
    expect(restore.enabled, isFalse);
    expect(find.text('Purchases open in a later update.'), findsOneWidget);
    expect(find.text('0.1.0'), findsOneWidget);
  });

  testWidgets('clearing every drawing can be undone from the toast', (tester) async {
    final ref = await pumpScreen(tester, const SettingsScreen());
    ref.read(drawingsProvider.notifier).save(title: 'Kitchen bowl');
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(settingsClearDrawingsKey));
    await tester.pumpAndSettle();
    expect(find.text('Clear all drawings?'), findsOneWidget);

    await tester.tap(find.text('Clear'));
    await tester.pumpAndSettle();
    expect(ref.read(drawingsProvider).single.isDeleted, isTrue);

    final toast = ref.read(toastQueueProvider).single;
    expect(toast.actionLabel, 'Undo');
    ref.read(toastQueueProvider.notifier).runAction(toast.id);
    await tester.pumpAndSettle();

    expect(ref.read(drawingsProvider).single.isDeleted, isFalse);
  });

  testWidgets('keeping them leaves the drawings alone', (tester) async {
    final ref = await pumpScreen(tester, const SettingsScreen());
    ref.read(drawingsProvider.notifier).save(title: 'Kitchen bowl');
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(settingsClearDrawingsKey));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keep them'));
    await tester.pumpAndSettle();

    expect(ref.read(drawingsProvider).single.isDeleted, isFalse);
    expect(ref.read(toastQueueProvider), isEmpty);
  });
}
