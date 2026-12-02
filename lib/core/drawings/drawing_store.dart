import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/drawing.dart';
import '../storage/platform_preferences.dart';

/// Where saved drawings are kept between launches (D-077). A drawing is a small
/// record of title, date, motif and its soft-delete stamp, so one JSON document
/// holds the lot without a database.
abstract interface class DrawingStore {
  Future<List<Drawing>> read();

  Future<void> write(List<Drawing> drawings);
}

/// Overridden with a fake in tests.
final drawingStoreProvider = Provider<DrawingStore>((ref) => const PreferencesDrawingStore());

/// The one adapter over the platform's preferences.
class PreferencesDrawingStore implements DrawingStore {
  const PreferencesDrawingStore();

  static const _key = 'drawings.all';

  @override
  Future<List<Drawing>> read() async {
    final preferences = await platformPreferences();
    if (preferences == null) return const <Drawing>[];

    final raw = preferences.getString(_key);
    if (raw == null) return const <Drawing>[];

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const <Drawing>[];
      return <Drawing>[for (final record in decoded) ?Drawing.tryFromJson(record)];
    } on FormatException {
      // An unreadable document is no drawings, not a crash on launch. The value
      // stays where it is so a future format can try to recover it.
      return const <Drawing>[];
    }
  }

  @override
  Future<void> write(List<Drawing> drawings) async {
    final preferences = await platformPreferences();
    if (preferences == null) return;

    await preferences.setString(
      _key,
      jsonEncode(<Map<String, Object?>>[for (final drawing in drawings) drawing.toJson()]),
    );
  }
}
