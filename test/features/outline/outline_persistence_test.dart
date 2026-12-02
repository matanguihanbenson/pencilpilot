import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pencilpilot/features/outline/outline_converter.dart';
import 'package:pencilpilot/features/outline/outline_state.dart';
import 'package:pencilpilot/features/outline/outline_store.dart';
import 'package:pencilpilot/features/outline/outline_studio_screen.dart';
import 'package:pencilpilot/features/outline/photo_picker_port.dart';
import 'package:pencilpilot/shared/widgets/guide_art.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/screen_harness.dart';
import '../../support/storage_fakes.dart';

Uint8List _png() {
  final image = img.Image(width: 8, height: 8);
  img.fill(image, color: img.ColorRgb8(255, 255, 255));
  return Uint8List.fromList(img.encodePng(image));
}

class _Picker implements PhotoPickerPort {
  @override
  Future<Uint8List?> pickPhoto() async => _png();
}

class _Converter extends OutlineConverter {
  _Converter();

  static final outline = Uint8List.fromList(<int>[137, 80, 78, 71, 1, 2, 3]);

  @override
  Future<Uint8List> convert(
    Uint8List photo, {
    required double detail,
    required double thickness,
  }) async =>
      outline;
}

/// One launch: the store is read before the first frame and handed to the
/// controller, exactly as `main` does.
Future<ProviderContainer> launch(OutlineStore store) async {
  final restored = await store.read();
  final container = ProviderContainer(
    overrides: [
      outlineStoreProvider.overrideWithValue(store),
      restoredOutlineProvider.overrideWithValue(restored),
      photoPickerProvider.overrideWithValue(_Picker()),
      outlineConverterProvider.overrideWithValue(_Converter()),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

Future<void> _makeOutline(ProviderContainer container) async {
  final controller = container.read(outlineControllerProvider.notifier);
  await controller.pickPhoto();
  await controller.convert();
  await controller.flush();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  test('the current outline survives a relaunch', () async {
    final store = FakeOutlineStore();
    final firstLaunch = await launch(store);
    await _makeOutline(firstLaunch);
    firstLaunch.dispose();

    final relaunch = await launch(store);
    final state = relaunch.read(outlineControllerProvider);

    expect(state.outline, _Converter.outline);
    expect(state.hasOutline, isTrue);
    expect(state.hasContent, isTrue);
    // Only the converted outline is kept; converting again needs a new photo.
    expect(state.photo, isNull);
    expect(state.failure, isNull);
    expect(state.busy, isFalse);
  });

  test('detail and thickness survive a relaunch', () async {
    final store = FakeOutlineStore();
    final firstLaunch = await launch(store);
    final controller = firstLaunch.read(outlineControllerProvider.notifier);

    // Last thickness change wins: the reconvert timer is not awaited, and the
    // stored value follows the state at write time.
    controller.setDetail(1.4);
    controller.setThickness(3.0);
    await controller.flush();
    firstLaunch.dispose();

    final relaunch = await launch(store);
    final state = relaunch.read(outlineControllerProvider);

    expect(state.detail, 1.4);
    expect(state.thickness, 3.0);
  });

  test('clearing the studio clears the stored outline', () async {
    final store = FakeOutlineStore();
    final firstLaunch = await launch(store);
    await _makeOutline(firstLaunch);

    final controller = firstLaunch.read(outlineControllerProvider.notifier);
    controller.clearPhoto();
    await controller.flush();
    firstLaunch.dispose();

    // The settings stay, the outline does not.
    expect(store.stored, isNotNull);
    expect(store.stored!.outline, isNull);

    final relaunch = await launch(store);
    expect(relaunch.read(outlineControllerProvider).hasContent, isFalse);
  });

  testWidgets('the studio shows the restored outline and offers a new photo', (tester) async {
    final draft = OutlineDraft(outline: _png(), detail: 1.2, thickness: 2.0);

    await pumpScreen(
      tester,
      const OutlineStudioScreen(),
      overrides: [restoredOutlineProvider.overrideWithValue(draft)],
    );

    final art = tester.widget<GuideArt>(find.byKey(outlineImageKey));
    expect(art.guide.imageBytes, draft.outline);
    expect(find.text('No photo yet'), findsNothing);
    // A restored outline has no source photo, so converting needs a new one.
    expect(tester.widget<FilledButton>(find.byKey(outlineConvertKey)).onPressed, isNull);
    expect(find.byKey(outlineClearKey), findsOneWidget);
  });

  test('a restored draft with out-of-range values is clamped', () async {
    // The outline clamps its restored values with the preference-style ranges on
    // its own, so a damaged draft cannot reach a slider.
    final draft = OutlineDraft(outline: _png(), detail: 9, thickness: 99);
    final container = ProviderContainer(
      overrides: [restoredOutlineProvider.overrideWithValue(draft)],
    );
    addTearDown(container.dispose);

    final state = container.read(outlineControllerProvider);
    expect(state.detail, OutlineController.maxDetail);
    expect(state.thickness, maxOutlineThickness);
  });

  test('a damaged stored outline loads an empty studio', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'flutter.outline.current': '{"outline": "%%not-base64%%", "detail": 1, "thickness": 1}',
    });

    expect(await const PreferencesOutlineStore().read(), isNull);
  });
}
