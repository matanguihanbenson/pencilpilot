import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pencilpilot/app/app.dart';
import 'package:pencilpilot/app/router.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<NavigatorState> _pumpApp(WidgetTester tester) async {
  await tester.pumpWidget(const ProviderScope(child: PencilPilotApp()));
  return tester.state<NavigatorState>(find.byType(Navigator).first);
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  group('route table', () {
    test('covers the Section 3 inventory', () {
      expect(
        AppRouter.routes.keys,
        containsAll(<String>[
          AppRoutes.home,
          AppRoutes.settings,
          AppRoutes.templateDetail,
          AppRoutes.traceSession,
          AppRoutes.lessonPlayer,
          AppRoutes.outlineStudio,
          AppRoutes.paywall,
        ]),
      );
    });

    testWidgets('every flow route opens and closes without an error', (tester) async {
      final navigator = await _pumpApp(tester);
      final flowRoutes = AppRouter.routes.keys.where((name) => name != AppRoutes.home);

      for (final name in flowRoutes) {
        navigator.pushNamed(name);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: name);

        navigator.pop();
        await tester.pumpAndSettle();
      }
    });

    testWidgets('an unknown route lands on a page with a way back', (tester) async {
      final navigator = await _pumpApp(tester);

      navigator.pushNamed('/not-a-screen');
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('/not-a-screen'), findsOneWidget);
      expect(find.byType(BackButton), findsOneWidget);
    });
  });
}
