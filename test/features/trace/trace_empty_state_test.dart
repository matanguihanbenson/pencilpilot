import 'package:flutter_test/flutter_test.dart';
import 'package:pencilpilot/core/models/guide_source.dart';
import 'package:pencilpilot/core/state/guide_provider.dart';
import 'package:pencilpilot/features/trace/trace_screen.dart';
import 'package:pencilpilot/shared/widgets/guide_art.dart';

import '../../support/screen_harness.dart';

void main() {
  testWidgets('with no outline the stage asks for one instead of a blank sheet', (tester) async {
    await pumpScreen(tester, const TraceScreen());

    expect(find.text('No outline yet'), findsOneWidget);
    expect(find.byKey(traceChooseOutlineKey), findsOneWidget);
    expect(find.byType(GuideArt), findsNothing);
  });

  testWidgets('choosing an outline opens the outline studio', (tester) async {
    await pumpScreen(tester, const TraceScreen());

    await tester.tap(find.byKey(traceChooseOutlineKey));
    await tester.pumpAndSettle();

    expect(find.text('Outline Studio'), findsOneWidget);
  });

  testWidgets('with an outline loaded the stage shows it and no empty state', (tester) async {
    final ref = await pumpScreen(tester, const TraceScreen());
    ref.read(traceGuideProvider.notifier).show(
          const GuideSource.motif(title: 'House plant', motif: GuideMotif.rings),
        );
    await tester.pumpAndSettle();

    expect(find.text('No outline yet'), findsNothing);
    expect(find.byKey(traceChooseOutlineKey), findsNothing);
    expect(find.byType(GuideArt), findsOneWidget);
  });
}
