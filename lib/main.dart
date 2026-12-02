import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'core/drawings/drawing_store.dart';
import 'core/state/catalog_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // The library loads before the first frame, so a relaunch shows the saved
  // drawings instead of an empty gallery that fills in a moment later (D-077).
  final drawings = await const PreferencesDrawingStore().read();

  runApp(
    ProviderScope(
      overrides: [restoredDrawingsProvider.overrideWithValue(drawings)],
      child: const PencilPilotApp(),
    ),
  );
}
