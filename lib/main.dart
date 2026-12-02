import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'core/drawings/drawing_store.dart';
import 'core/state/catalog_state.dart';
import 'core/state/user_preferences.dart';
import 'core/storage/user_preferences_store.dart';
import 'features/outline/outline_state.dart';
import 'features/outline/outline_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // The library, the tracing settings and the current outline load before the
  // first frame, so a relaunch opens where the user left off instead of an empty
  // gallery or a blank studio that fills in a moment later (D-077, D-078).
  final drawings = await const PreferencesDrawingStore().read();
  final preferences = await const PreferencesUserPreferencesStore().read();
  final outline = await const PreferencesOutlineStore().read();

  runApp(
    ProviderScope(
      overrides: [
        restoredDrawingsProvider.overrideWithValue(drawings),
        restoredUserPreferencesProvider.overrideWithValue(preferences),
        restoredOutlineProvider.overrideWithValue(outline),
      ],
      child: const PencilPilotApp(),
    ),
  );
}
