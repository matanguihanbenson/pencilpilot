import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pencilpilot/app/router.dart';

void main() {
  group('route table', () {
    test('every named route resolves to a page route', () {
      for (final name in AppRoutes.all) {
        final route = AppRouter.onGenerateRoute(RouteSettings(name: name));
        expect(route, isA<MaterialPageRoute<dynamic>>(), reason: name);
        expect(route.settings.name, name);
      }
    });

    test('an unknown route still resolves instead of dead ending', () {
      final route = AppRouter.onGenerateRoute(const RouteSettings(name: '/not-a-screen'));
      expect(route, isA<MaterialPageRoute<dynamic>>());
    });

    test('the route inventory matches spec Section 3', () {
      expect(
        AppRoutes.all,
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
  });
}
