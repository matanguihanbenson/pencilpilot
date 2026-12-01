import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pencilpilot/app/app.dart';
import 'package:pencilpilot/app/router.dart';
import 'package:pencilpilot/features/trace/widgets/trace_stage.dart';

void main() {
  // Walks the real navigation path, because the route table is the only place
  // the screen is named and a placeholder left in that table still opens.
  testWidgets('the trace route renders the stage', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: PencilPilotApp()));

    tester.state<NavigatorState>(find.byType(Navigator).first).pushNamed(AppRoutes.traceSession);
    await tester.pumpAndSettle();

    expect(find.byType(TraceStage), findsOneWidget);
    expect(find.text('Trace Session'), findsOneWidget);
  });
}
