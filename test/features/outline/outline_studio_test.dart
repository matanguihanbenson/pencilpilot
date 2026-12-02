import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pencilpilot/core/errors/app_error_code.dart';
import 'package:pencilpilot/core/errors/app_failure.dart';
import 'package:pencilpilot/core/state/guide_provider.dart';
import 'package:pencilpilot/features/outline/outline_converter.dart';
import 'package:pencilpilot/features/outline/outline_state.dart';
import 'package:pencilpilot/features/outline/outline_studio_screen.dart';
import 'package:pencilpilot/features/outline/photo_picker_port.dart';
import 'package:pencilpilot/features/trace/widgets/trace_stage.dart';

import '../../support/screen_harness.dart';

Uint8List _png() {
  final image = img.Image(width: 12, height: 12);
  img.fill(image, color: img.ColorRgb8(255, 255, 255));
  img.fillRect(image, x1: 3, y1: 3, x2: 9, y2: 9, color: img.ColorRgb8(0, 0, 0));
  return Uint8List.fromList(img.encodePng(image));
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
      outlineConverterProvider.overrideWithValue(converter ?? const _FakeConverter()),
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
    expect(find.text('Convert again'), findsOneWidget);
    expect(tester.widget<FilledButton>(find.byKey(outlineUseGuideKey)).onPressed, isNotNull);
  });

  testWidgets('a conversion that fails shows the coded error', (tester) async {
    final ref = await _pumpStudio(
      tester,
      converter: const _FakeConverter(failure: AppFailure(AppErrorCode.conversionFailed)),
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
  const _FakeConverter({this.failure});

  final AppFailure? failure;

  @override
  Future<Uint8List> convert(Uint8List photo, {required double detail}) async {
    final failure = this.failure;
    if (failure != null) throw failure;
    return _png();
  }
}
