import 'package:flutter/material.dart';

import '../shared/widgets/phase_placeholder.dart';
import 'app_shell.dart';

/// The complete route inventory from spec Section 3. Adding a name here is a
/// product decision, so the list stays closed until a recorded decision opens
/// a screen.
abstract final class AppRoutes {
  static const home = '/';
  static const settings = '/settings';
  static const templateDetail = '/template';
  static const traceSession = '/trace';
  static const lessonPlayer = '/lesson';
  static const outlineStudio = '/outline';
  static const paywall = '/paywall';

  static const all = <String>[
    home,
    settings,
    templateDetail,
    traceSession,
    lessonPlayer,
    outlineStudio,
    paywall,
  ];
}

/// One route table for the app. v1 has no deep links and no nested shell routes,
/// so the framework's own named routes are enough and no routing package is
/// adopted (DECISIONS.md D-018).
abstract final class AppRouter {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final builder = _builders[settings.name];
    if (builder == null) {
      return MaterialPageRoute<dynamic>(
        builder: (_) => PhasePlaceholder(title: settings.name ?? 'Unknown route', asRoute: true),
        settings: settings,
      );
    }
    return MaterialPageRoute<dynamic>(builder: builder, settings: settings);
  }

  static final Map<String, WidgetBuilder> _builders = <String, WidgetBuilder>{
    AppRoutes.home: (_) => const AppShell(),
    AppRoutes.settings: (_) => const PhasePlaceholder(title: 'Settings', asRoute: true),
    AppRoutes.templateDetail: (_) => const PhasePlaceholder(title: 'Template Detail', asRoute: true),
    AppRoutes.traceSession: (_) => const PhasePlaceholder(title: 'Trace Session', asRoute: true),
    AppRoutes.lessonPlayer: (_) => const PhasePlaceholder(title: 'Lesson Player', asRoute: true),
    AppRoutes.outlineStudio: (_) => const PhasePlaceholder(title: 'Outline Studio', asRoute: true),
    AppRoutes.paywall: (_) => const PhasePlaceholder(title: 'Paywall', asRoute: true),
  };
}
