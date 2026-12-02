import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pencilpilot/app/router.dart';
import 'package:pencilpilot/core/models/guide_source.dart';
import 'package:pencilpilot/core/state/guide_provider.dart';
import 'package:pencilpilot/features/lightbox/channel_lightbox_display.dart';
import 'package:pencilpilot/features/lightbox/lightbox_display_port.dart';
import 'package:pencilpilot/features/lightbox/lightbox_screen.dart';
import 'package:pencilpilot/features/outline/outline_converter.dart';
import 'package:pencilpilot/features/outline/outline_studio_screen.dart';
import 'package:pencilpilot/features/outline/photo_picker_port.dart';
import 'package:pencilpilot/shared/widgets/guide_art.dart';

import '../../support/screen_harness.dart';

/// Counts the display calls so the screen's own enter and exit are provable
/// without a platform window behind the test.
class _FakeDisplay implements LightboxDisplayPort {
  int entered = 0;
  int exited = 0;

  @override
  Future<void> enter() async => entered++;

  @override
  Future<void> exit() async => exited++;
}

class _PreloadedGuide extends TraceGuideController {
  _PreloadedGuide(this.guide);

  final GuideSource? guide;

  @override
  GuideSource? build() => guide;
}

class _FakePicker implements PhotoPickerPort {
  _FakePicker(this.bytes);

  final Uint8List? bytes;

  @override
  Future<Uint8List?> pickPhoto() async => bytes;
}

class _FakeConverter extends OutlineConverter {
  _FakeConverter();

  static final outline = Uint8List.fromList(<int>[137, 80, 78, 71]);

  @override
  Future<Uint8List> convert(
    Uint8List photo, {
    required double detail,
    required double thickness,
  }) async =>
      outline;
}

final _photo = Uint8List.fromList(<int>[1, 2, 3]);
const _guide = GuideSource.motif(title: 'Rings', motif: GuideMotif.rings);

Future<void> _pumpLightbox(
  WidgetTester tester, {
  bool withGuide = true,
  GuideSource? guide,
  _FakeDisplay? display,
  Size surface = const Size(400, 800),
}) async {
  final source = withGuide ? (guide ?? _guide) : null;

  await pumpScreen(
    tester,
    const SizedBox.shrink(),
    surface: surface,
    overrides: [
      traceGuideProvider.overrideWith(() => _PreloadedGuide(source)),
      lightboxDisplayProvider.overrideWithValue(display ?? _FakeDisplay()),
    ],
  );
  // Paper mode is pushed over another screen, as it is from the studio, so a
  // held exit has a route to close and leaving really leaves.
  tester.state<NavigatorState>(find.byType(Navigator)).pushNamed(AppRoutes.lightbox);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows the chosen outline across the whole screen', (tester) async {
    await _pumpLightbox(tester);

    final art = tester.widget<GuideArt>(find.byKey(lightboxGuideKey));
    expect(art.guide.motif, GuideMotif.rings);
    expect(tester.getSize(find.byKey(lightboxGuideKey)), const Size(400, 800));
  });

  testWidgets('holds the screen bright and awake while it is open', (tester) async {
    final display = _FakeDisplay();
    await _pumpLightbox(tester, display: display);

    expect(display.entered, 1);
    expect(display.exited, 0);
  });

  testWidgets('a hand resting on the stage does not close the mode', (tester) async {
    await _pumpLightbox(tester);

    await tester.tapAt(tester.getCenter(find.byType(Scaffold)));
    await tester.pumpAndSettle();

    expect(find.byType(LightboxScreen), findsOneWidget);
    expect(find.byKey(lightboxGuideKey), findsOneWidget);
  });

  testWidgets('a held exit closes the mode and restores the screen', (tester) async {
    final display = _FakeDisplay();
    await _pumpLightbox(tester, display: display);

    await tester.longPress(find.byKey(lightboxExitKey));
    await tester.pumpAndSettle();

    expect(find.byType(LightboxScreen), findsNothing);
    expect(display.exited, 1);
  });

  testWidgets('holds on a phone turned sideways as well as upright', (tester) async {
    await _pumpLightbox(tester, surface: const Size(900, 500));

    expect(find.byType(LightboxScreen), findsOneWidget);
    expect(find.byKey(lightboxGuideKey), findsOneWidget);
    expect(tester.getSize(find.byKey(lightboxGuideKey)), const Size(900, 500));
  });

  testWidgets('says what to do when it opens without an outline', (tester) async {
    await _pumpLightbox(tester, withGuide: false);

    expect(find.text('Choose an outline first, then open paper mode.'), findsOneWidget);
    expect(find.byKey(lightboxGuideKey), findsNothing);
  });

  testWidgets('opens from the studio with the outline it just made', (tester) async {
    await pumpScreen(
      tester,
      const OutlineStudioScreen(),
      overrides: [
        photoPickerProvider.overrideWithValue(_FakePicker(_photo)),
        outlineConverterProvider.overrideWithValue(_FakeConverter()),
        lightboxDisplayProvider.overrideWithValue(_FakeDisplay()),
      ],
    );

    await tester.tap(find.byKey(outlinePickKey));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(outlineConvertKey));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(outlinePaperKey));
    await tester.pumpAndSettle();

    expect(find.byType(LightboxScreen), findsOneWidget);
    final art = tester.widget<GuideArt>(find.byKey(lightboxGuideKey));
    expect(art.guide.imageBytes, _FakeConverter.outline);
  });

  testWidgets('the studio offers paper mode only once an outline exists', (tester) async {
    await pumpScreen(
      tester,
      const OutlineStudioScreen(),
      overrides: [
        photoPickerProvider.overrideWithValue(_FakePicker(_photo)),
        outlineConverterProvider.overrideWithValue(_FakeConverter()),
        lightboxDisplayProvider.overrideWithValue(_FakeDisplay()),
      ],
    );

    expect(find.text('Trace on paper'), findsOneWidget);
    expect(tester.widget<OutlinedButton>(find.byKey(outlinePaperKey)).onPressed, isNull);

    await tester.tap(find.byKey(outlinePickKey));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(outlineConvertKey));
    await tester.pumpAndSettle();

    expect(tester.widget<OutlinedButton>(find.byKey(outlinePaperKey)).onPressed, isNotNull);
  });

  testWidgets('the trace route is in the app route table', (tester) async {
    expect(AppRouter.routes, contains(AppRoutes.lightbox));
  });
}
