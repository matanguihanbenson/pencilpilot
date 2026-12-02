import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/storage/platform_preferences.dart';

/// The outline worth reopening, with the two settings that describe it (D-078).
/// The raw photo is not kept: it can be large, and the converted outline is what
/// the user chose to trace. The outline is null once the studio is cleared,
/// while the settings that describe the next one stay.
@immutable
class OutlineDraft {
  const OutlineDraft({this.outline, required this.detail, required this.thickness});

  final Uint8List? outline;
  final double detail;
  final double thickness;
}

/// Where the current outline is kept between launches.
abstract interface class OutlineStore {
  Future<OutlineDraft?> read();

  Future<void> write(OutlineDraft draft);
}

/// Overridden with a fake in tests.
final outlineStoreProvider = Provider<OutlineStore>((ref) => const PreferencesOutlineStore());

class PreferencesOutlineStore implements OutlineStore {
  const PreferencesOutlineStore();

  static const _key = 'outline.current';

  @override
  Future<OutlineDraft?> read() async {
    final preferences = await platformPreferences();
    final raw = preferences?.getString(_key);
    if (raw == null) return null;

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;

      final outline = decoded['outline'];
      final detail = decoded['detail'];
      final thickness = decoded['thickness'];
      if (detail is! num || thickness is! num) return null;

      return OutlineDraft(
        outline: outline is String ? base64Decode(outline) : null,
        detail: detail.toDouble(),
        thickness: thickness.toDouble(),
      );
    } on FormatException {
      // A damaged image or document leaves the studio empty rather than
      // blocking a launch on data the user cannot repair.
      return null;
    }
  }

  @override
  Future<void> write(OutlineDraft draft) async {
    final preferences = await platformPreferences();
    if (preferences == null) return;

    await preferences.setString(
      _key,
      jsonEncode(<String, Object?>{
        'outline': draft.outline == null ? null : base64Encode(draft.outline!),
        'detail': draft.detail,
        'thickness': draft.thickness,
      }),
    );
  }
}
