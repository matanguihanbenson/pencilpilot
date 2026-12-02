import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pencilpilot/app/router.dart';
import 'package:pencilpilot/app/theme/app_theme.dart';

import 'account_fakes.dart';
import 'drawing_fakes.dart';
import 'ref_probe.dart';
import 'storage_fakes.dart';

/// Pumps one real screen with the app's own route table, so a tap that opens
/// another screen is the same navigation the running app does. Protein overrides
/// are passed through, which is how a test replaces the camera or photo picker.
///
/// The surface is a parameter for the same reason as `pumpTraceScreen`: the
/// layout has to be proven at the size the test names, not at one default.
Future<WidgetRef> pumpScreen(
  WidgetTester tester,
  Widget screen, {
  Size surface = const Size(800, 900),
  double textScale = 1,
  List<Override> overrides = const <Override>[],
}) async {
  tester.view.physicalSize = surface;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  WidgetRef? captured;

  // The screen under test takes the root entry, so MaterialApp keeps one route
  // table and a navigation to any other screen is the app's own route.
  final routes = <String, WidgetBuilder>{
    ...AppRouter.routes,
    Navigator.defaultRouteName: (_) => Stack(
          children: [
            screen,
            RefProbe(onRef: (ref) => captured = ref),
          ],
        ),
  };

  await tester.pumpWidget(
    ProviderScope(
      // A session store that never touches the platform, unless the test brings
      // its own; the real one is exercised by the persistence test.
      overrides: [
        emptyAccountStoreOverride(),
        emptyDrawingStoreOverride(),
        emptyUserPreferencesStoreOverride(),
        emptyOutlineStoreOverride(),
        ...overrides,
      ],
      child: MaterialApp(
        theme: AppTheme.charcoal(),
        routes: routes,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
      ),
    ),
  );

  return captured!;
}
