import 'package:flutter/material.dart';

import '../features/trace/trace_screen.dart';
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
}

/// One route table for the app. v1 has no deep links and no nested shell routes,
/// so MaterialApp's own route table is the whole router and no routing package
/// is adopted (DECISIONS.md D-018).
abstract final class AppRouter {
  static final Map<String, WidgetBuilder> routes = <String, WidgetBuilder>{
    AppRoutes.home: (_) => const AppShell(),
    AppRoutes.settings: (_) => _flow('Settings'),
    AppRoutes.templateDetail: (_) => _flow('Template Detail'),
    AppRoutes.traceSession: (_) => const TraceScreen(),
    AppRoutes.lessonPlayer: (_) => _flow('Lesson Player'),
    AppRoutes.outlineStudio: (_) => _flow('Outline Studio'),
    AppRoutes.paywall: (_) => _flow('Paywall'),
  };

  /// An unknown route stays on screen instead of dead ending. The app bar keeps
  /// the back control so the user is never trapped.
  static Route<dynamic> onUnknownRoute(RouteSettings settings) {
    return MaterialPageRoute<dynamic>(
      builder: (_) => _flow(settings.name ?? 'Unknown route'),
      settings: settings,
    );
  }

  static Widget _flow(String title) {
    return Scaffold(appBar: AppBar(), body: PhasePlaceholder(title: title));
  }
}
