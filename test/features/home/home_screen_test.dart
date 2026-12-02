import 'package:flutter_test/flutter_test.dart';
import 'package:pencilpilot/core/models/guide_source.dart';
import 'package:pencilpilot/core/state/guide_provider.dart';
import 'package:pencilpilot/features/home/home_screen.dart';
import 'package:pencilpilot/features/trace/widgets/trace_stage.dart';

import '../../support/screen_harness.dart';

void main() {
  testWidgets('home offers tracing and both ways to make a guide', (tester) async {
    await pumpScreen(tester, const HomeScreen());

    expect(find.text('Pick a picture, trace it, hold a real drawing.'), findsOneWidget);
    expect(find.byKey(homeStartTracingKey), findsOneWidget);
    expect(find.byKey(homePhotoToSketchKey), findsOneWidget);
    expect(find.byKey(homeLessonsKey), findsOneWidget);
    expect(find.text('Nothing saved yet'), findsOneWidget);
  });

  testWidgets('photo to sketch opens the outline studio', (tester) async {
    await pumpScreen(tester, const HomeScreen());

    await tester.tap(find.byKey(homePhotoToSketchKey));
    await tester.pumpAndSettle();

    expect(find.text('Outline Studio'), findsOneWidget);
  });

  testWidgets('lessons open the lesson list', (tester) async {
    await pumpScreen(tester, const HomeScreen());

    await tester.tap(find.byKey(homeLessonsKey));
    await tester.pumpAndSettle();

    expect(find.text('First lines'), findsOneWidget);
  });

  testWidgets('start tracing with no outline asks for one first', (tester) async {
    final ref = await pumpScreen(tester, const HomeScreen());

    await tester.tap(find.byKey(homeStartTracingKey));
    await tester.pumpAndSettle();

    // The camera session waits until there is an outline to trace.
    expect(find.text('Outline Studio'), findsOneWidget);
    expect(find.byType(TraceStage), findsNothing);
    expect(ref.read(traceGuideProvider), isNull);
  });

  testWidgets('start tracing never resumes the loaded outline', (tester) async {
    final ref = await pumpScreen(tester, const HomeScreen());
    ref.read(traceGuideProvider.notifier).show(
          const GuideSource.motif(title: 'House plant', motif: GuideMotif.rings),
        );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(homeStartTracingKey));
    await tester.pumpAndSettle();

    // A new session: the old guide is dropped and the picker opens.
    expect(ref.read(traceGuideProvider), isNull);
    expect(find.text('Outline Studio'), findsOneWidget);
    expect(find.byType(TraceStage), findsNothing);
  });
}
