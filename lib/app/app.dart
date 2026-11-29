import 'package:flutter/material.dart';

import '../shared/toast/toast_host.dart';
import 'app_shell.dart';
import 'router.dart';
import 'theme/app_theme.dart';

class PencilPilotApp extends StatelessWidget {
  const PencilPilotApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PencilPilot',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.charcoal(),
      initialRoute: AppRoutes.home,
      onGenerateRoute: AppRouter.onGenerateRoute,
      builder: (context, child) => ToastHost(child: child ?? const SizedBox.shrink()),
    );
  }
}

/// Root scaffold destination. Declared here so the route table has no hole for
/// the app's start screen.
class AppRoot extends StatelessWidget {
  const AppRoot({super.key});

  @override
  Widget build(BuildContext context) => const AppShell();
}
