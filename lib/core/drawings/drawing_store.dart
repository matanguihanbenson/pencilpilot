import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/drawing.dart';

/// Where saved drawings are kept between launches (D-077). A drawing is a small
/// record of title, date, motif and its soft-delete stamp, so one JSON document
/// holds the lot without a database.
abstract interface class DrawingStore {
  Future<List<Drawing>> read();

  Future<void> write(List<Drawing> drawings);
}

/// Overridden with a fake in tests.
final drawingStoreProvider = Provider<DrawingStore>((ref) => const PreferencesDrawingStore());

/// The one adapter over the platform's preferences, with a versioned record so
/// a later store can migrate this document instead of guessing its shape.
class PreferencesDrawingStore implements DrawingStore {
  const PreferencesDrawingStore();

  static const _key = 'drawings.all';
  static const _version = 1;

  Future<SharedPreferences?> _preferences() async {
    try {
      return await SharedPreferences.getInstance();
    } catch (_) {
      // A target without the preferences plugin (web, a widget test) simply has
      // no stored drawings; drawing itself never depends on the store.
      return null;
    }
  }

  @override
  Future<List<Drawing>> read() async {
    final preferences = await _preferences();
    if (preferences == null) return const <Drawing>[];

    final raw = preferences.getString(_key);
    if (raw == null) return const <Drawing>[];

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map || decoded['version'] != _version) return const <Drawing>[];

      final records = decoded['drawings'];
      if (records is! List) return const <Drawing>[];

      return <Drawing>[for (final record in records) ?Drawing.tryFromJson(record)];
    } on FormatException {
      // An unreadable document is no drawings, not a crash on launch. The file
      // stays where it is so a future version can try to recover it.
      return const <Drawing>[];
    }
  }

  @override
  Future<void> write(List<Drawing> drawings) async {
    final preferences = await _preferences();
    if (preferences == null) return;

    await preferences.setString(
      _key,
      jsonEncode(<String, Object?>{
        'version': _version,
        'drawings': <Map<String, Object?>>[for (final drawing in drawings) drawing.toJson()],
      }),
    );
  }
}
