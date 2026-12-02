import 'package:flutter/material.dart';

import '../features/lessons/lesson_player_screen.dart';
import '../features/lessons/lessons_screen.dart';
import '../features/lightbox/lightbox_screen.dart';
import '../features/outline/outline_studio_screen.dart';
import '../features/paywall/paywall_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/trace/trace_screen.dart';
import '../shared/widgets/phase_placeholder.dart';
import 'app_shell.dart';

/// The complete route inventory from spec Section 3, plus the lessons list the
/// lesson player opens from. Adding a name here is a product decision, so the
/// list stays closed until a recorded decision opens a screen.
abstract final class AppRoutes {
  static const home = '/';
  static const settings = '/settings';
  static const templateDetail = '/template';
  static const traceSession = '/trace';
  static const lessons = '/lessons';
  static const lessonPlayer = '/lesson';
  static const outlineStudio = '/outline';

  /// The paper-tracing mode: the outline on the screen at full brightness, for
  /// tracing on thin paper laid over it (D-071).
  static const lightbox = '/paper';
  static const paywall = '/paywall';
}

/// One route table for the app. v1 has no deep links and no nested shell routes,
/// so MaterialApp's own route table is the whole router and no routing package
/// is adopted (DECISIONS.md D-018).
abstract final class AppRouter {
  static final Map<String, WidgetBuilder> routes = <String, WidgetBuilder>{
    AppRoutes.home: (_) => const AppShell(),
    AppRoutes.settings: (_) => const SettingsScreen(),
    AppRoutes.templateDetail: (_) => _flow('Template Detail'),
    AppRoutes.traceSession: (_) => const TraceScreen(),
    AppRoutes.lessons: (_) => const LessonsScreen(),
    AppRoutes.lessonPlayer: (_) => const LessonPlayerScreen(),
    AppRoutes.outlineStudio: (_) => const OutlineStudioScreen(),
    AppRoutes.lightbox: (_) => const LightboxScreen(),
    AppRoutes.paywall: (_) => const PaywallScreen(),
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
