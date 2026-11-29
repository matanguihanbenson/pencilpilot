import 'package:flutter/material.dart';

import '../shared/toast/toast_host.dart';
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
      routes: AppRouter.routes,
      onUnknownRoute: AppRouter.onUnknownRoute,
      builder: (context, child) => ToastHost(child: child ?? const SizedBox.shrink()),
    );
  }
}
