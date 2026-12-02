import 'package:flutter_test/flutter_test.dart';
import 'package:pencilpilot/core/models/guide_source.dart';
import 'package:pencilpilot/core/state/guide_provider.dart';
import 'package:pencilpilot/features/lessons/lesson_player_screen.dart';
import 'package:pencilpilot/features/lessons/lessons_screen.dart';
import 'package:pencilpilot/features/trace/widgets/trace_stage.dart';

import '../../support/screen_harness.dart';

void main() {
  testWidgets('the packs are listed with their level and steps', (tester) async {
    await pumpScreen(tester, const LessonsScreen());

    expect(find.text('First lines'), findsOneWidget);
    expect(find.text('Curves and circles'), findsOneWidget);
    expect(find.text('Start here'), findsOneWidget);
    expect(find.text('Practice'), findsOneWidget);
    expect(find.text('4 steps'), findsNWidgets(2));
    expect(find.text('3 steps'), findsOneWidget);
  });

  testWidgets('a lesson opens at its first step and walks to tracing', (tester) async {
    final ref = await pumpScreen(tester, const LessonsScreen());

    await tester.tap(find.text('First lines'));
    await tester.pumpAndSettle();

    expect(find.text('Step 1 of 4'), findsOneWidget);
    expect(find.text('Prop the phone'), findsOneWidget);
    expect(find.byKey(lessonBackKey), findsNothing);

    await tester.tap(find.byKey(lessonNextKey));
    await tester.pumpAndSettle();
    expect(find.text('Step 2 of 4'), findsOneWidget);

    await tester.tap(find.byKey(lessonBackKey));
    await tester.pumpAndSettle();
    expect(find.text('Step 1 of 4'), findsOneWidget);

    for (var step = 1; step < 4; step++) {
      await tester.tap(find.byKey(lessonNextKey));
      await tester.pumpAndSettle();
    }
    expect(find.byKey(lessonStartTracingKey), findsOneWidget);

    await tester.tap(find.byKey(lessonStartTracingKey));
    await tester.pumpAndSettle();

    expect(ref.read(traceGuideProvider)?.motif, GuideMotif.rings);
    expect(find.byType(TraceStage), findsOneWidget);
  });

  testWidgets('the player says to pick a lesson when opened directly', (tester) async {
    await pumpScreen(tester, const LessonPlayerScreen());

    expect(find.text('Pick a lesson first'), findsOneWidget);
  });
}
