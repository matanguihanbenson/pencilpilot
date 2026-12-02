import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pencilpilot/app/theme/app_colors.dart';
import 'package:pencilpilot/core/errors/app_error_code.dart';
import 'package:pencilpilot/core/errors/app_failure.dart';
import 'package:pencilpilot/core/state/guide_provider.dart';
import 'package:pencilpilot/features/outline/outline_converter.dart';
import 'package:pencilpilot/features/outline/outline_state.dart';
import 'package:pencilpilot/features/outline/outline_studio_screen.dart';
import 'package:pencilpilot/features/outline/photo_picker_port.dart';
import 'package:pencilpilot/features/trace/widgets/trace_stage.dart';
import 'package:pencilpilot/shared/widgets/guide_art.dart';

import '../../support/screen_harness.dart';

Uint8List _png({int width = 12, int height = 12}) {
  final image = img.Image(width: width, height: height);
  img.fill(image, color: img.ColorRgb8(255, 255, 255));
  img.fillRect(
    image,
    x1: width ~/ 4,
    y1: height ~/ 4,
    x2: width * 3 ~/ 4,
    y2: height * 3 ~/ 4,
    color: img.ColorRgb8(0, 0, 0),
  );
  return Uint8List.fromList(img.encodePng(image));
}

Color? _surfaceColour(WidgetTester tester) {
  return tester.widget<ColoredBox>(find.byKey(outlineSurfaceKey)).color;
}

Future<WidgetRef> _pumpStudio(
  WidgetTester tester, {
  PhotoPickerPort? picker,
  OutlineConverter? converter,
}) {
  return pumpScreen(
    tester,
    const OutlineStudioScreen(),
    overrides: [
      photoPickerProvider.overrideWithValue(picker ?? _FakePicker(_png())),
      outlineConverterProvider.overrideWithValue(converter ?? _FakeConverter()),
    ],
  );
}

void main() {
  testWidgets('with no photo the studio says what to do', (tester) async {
    await _pumpStudio(tester);

    expect(find.text('No photo yet'), findsOneWidget);
    // One pick action, in the empty state, not a second copy in the bar.
    expect(find.text('Choose photo'), findsOneWidget);
    expect(tester.widget<FilledButton>(find.byKey(outlineConvertKey)).onPressed, isNull);
    expect(tester.widget<FilledButton>(find.byKey(outlineUseGuideKey)).onPressed, isNull);
  });

  testWidgets('choosing a photo shows it and allows a conversion', (tester) async {
    final ref = await _pumpStudio(tester);

    await tester.tap(find.byKey(outlinePickKey));
    await tester.pumpAndSettle();

    expect(ref.read(outlineControllerProvider).hasPhoto, isTrue);
    expect(find.byKey(outlineImageKey), findsOneWidget);
    // A raw photo is shown on the dark canvas, and is what is previewed.
    expect(_surfaceColour(tester), AppColors.charcoalRaised);
    expect(
      tester.widget<GuideArt>(find.byKey(outlineImageKey)).guide.imageBytes,
      _png(),
    );
    // With a photo chosen the bar offers a replacement.
    expect(find.text('Choose photo'), findsOneWidget);
    expect(tester.widget<FilledButton>(find.byKey(outlineConvertKey)).onPressed, isNotNull);
    expect(tester.widget<FilledButton>(find.byKey(outlineUseGuideKey)).onPressed, isNull);
  });

  testWidgets('converting shows the outline and allows a guide', (tester) async {
    final ref = await _pumpStudio(tester);

    await tester.tap(find.byKey(outlinePickKey));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(outlineConvertKey));
    await tester.pumpAndSettle();

    expect(ref.read(outlineControllerProvider).hasOutline, isTrue);
    // The preview shows the converted outline, not the photo, and puts it on
    // paper: dark ink on the dark canvas was invisible.
    expect(
      tester.widget<GuideArt>(find.byKey(outlineImageKey)).guide.imageBytes,
      _FakeConverter.outline,
    );
    expect(_surfaceColour(tester), AppColors.paper);
    expect(find.text('Convert again'), findsOneWidget);
    expect(tester.widget<FilledButton>(find.byKey(outlineUseGuideKey)).onPressed, isNotNull);
  });

  testWidgets('moving thickness re-converts so the preview follows the slider', (tester) async {
    final converter = _FakeConverter();
    final ref = await _pumpStudio(tester, converter: converter);

    await tester.tap(find.byKey(outlinePickKey));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(outlineConvertKey));
    await tester.pumpAndSettle();

    final before = tester.widget<GuideArt>(find.byKey(outlineImageKey)).guide.imageBytes;
    expect(converter.thicknesses, [minOutlineThickness]);

    await tester.drag(find.byKey(outlineThicknessKey), const Offset(500, 0));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();

    expect(ref.read(outlineControllerProvider).thickness, maxOutlineThickness);
    expect(converter.thicknesses, [minOutlineThickness, maxOutlineThickness]);
    final after = tester.widget<GuideArt>(find.byKey(outlineImageKey)).guide.imageBytes;
    expect(after, isNot(equals(before)));
  });

  testWidgets('removing the photo returns the studio to its empty state', (tester) async {
    final ref = await _pumpStudio(tester);

    await tester.tap(find.byKey(outlinePickKey));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(outlineConvertKey));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(outlineClearKey));
    await tester.pumpAndSettle();

    expect(ref.read(outlineControllerProvider).hasPhoto, isFalse);
    expect(ref.read(outlineControllerProvider).hasOutline, isFalse);
    expect(find.text('No photo yet'), findsOneWidget);
    expect(find.byKey(outlineImageKey), findsNothing);
    expect(find.byKey(outlineClearKey), findsNothing);
    expect(tester.widget<FilledButton>(find.byKey(outlineConvertKey)).onPressed, isNull);
    expect(tester.widget<FilledButton>(find.byKey(outlineUseGuideKey)).onPressed, isNull);
  });

  testWidgets('thickness stays inside its working range', (tester) async {
    final ref = await _pumpStudio(tester);
    final track = tester.getRect(find.byKey(outlineThicknessKey));

    await tester.tapAt(Offset(track.left + 2, track.center.dy));
    await tester.pumpAndSettle();
    expect(ref.read(outlineControllerProvider).thickness, minOutlineThickness);

    await tester.tapAt(Offset(track.right - 2, track.center.dy));
    await tester.pumpAndSettle();
    expect(ref.read(outlineControllerProvider).thickness, maxOutlineThickness);
  });

  testWidgets('a conversion that fails shows the coded error', (tester) async {
    final ref = await _pumpStudio(
      tester,
      converter: _FakeConverter(failure: const AppFailure(AppErrorCode.conversionFailed)),
    );

    await tester.tap(find.byKey(outlinePickKey));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(outlineConvertKey));
    await tester.pumpAndSettle();

    expect(ref.read(outlineControllerProvider).hasOutline, isFalse);
    expect(find.textContaining(AppErrorCode.conversionFailed.code), findsOneWidget);
    expect(tester.widget<FilledButton>(find.byKey(outlineConvertKey)).onPressed, isNotNull);
  });

  testWidgets('the detail slider stays inside its working range', (tester) async {
    final ref = await _pumpStudio(tester);

    await tester.drag(find.byKey(outlineDetailKey), const Offset(2000, 0));
    await tester.pumpAndSettle();
    expect(ref.read(outlineControllerProvider).detail, OutlineController.maxDetail);

    await tester.drag(find.byKey(outlineDetailKey), const Offset(-4000, 0));
    await tester.pumpAndSettle();
    expect(ref.read(outlineControllerProvider).detail, OutlineController.minDetail);
  });

  testWidgets('using the outline as a guide opens the trace sheet', (tester) async {
    final ref = await _pumpStudio(tester);

    await tester.tap(find.byKey(outlinePickKey));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(outlineConvertKey));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(outlineUseGuideKey));
    await tester.pumpAndSettle();

    expect(ref.read(traceGuideProvider)?.isPhoto, isTrue);
    expect(find.byType(TraceStage), findsOneWidget);
  });
}

class _FakePicker implements PhotoPickerPort {
  const _FakePicker(this.bytes);

  final Uint8List? bytes;

  @override
  Future<Uint8List?> pickPhoto() async => bytes;
}

class _FakeConverter implements OutlineConverter {
  _FakeConverter({this.failure});

  /// Deliberately not the photo's bytes, so a test can tell which one the
  /// studio is previewing.
  static final outline = _png(width: 16, height: 16);

  final AppFailure? failure;

  /// Every thickness the studio asked for, in order.
  final thicknesses = <double>[];

  @override
  Future<Uint8List> convert(
    Uint8List photo, {
    required double detail,
    required double thickness,
  }) async {
    final failure = this.failure;
    if (failure != null) throw failure;
    thicknesses.add(thickness);
    // A different page per call, so a test can see the preview follow.
    return thickness == minOutlineThickness
        ? outline
        : _png(width: 16 + thicknesses.length, height: 16);
  }
}
