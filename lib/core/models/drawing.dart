import 'package:flutter/foundation.dart';

import 'guide_source.dart';

/// A saved drawing. Soft delete is a timestamp as rules.md section 6 requires,
/// so a delete can be undone and a restore brings the record back unchanged.
///
/// Nothing here is persisted yet: the store is chosen in the storage spike
/// (D-031), so this record is what that store will serialise rather than a
/// parallel shape invented later.
@immutable
class Drawing {
  const Drawing({
    required this.id,
    required this.title,
    required this.createdAt,
    this.motif,
    this.deletedAt,
  });

  final String id;
  final String title;
  final DateTime createdAt;
  final GuideMotif? motif;
  final DateTime? deletedAt;

  bool get isDeleted => deletedAt != null;

  Drawing softDeleted(DateTime at) => Drawing(
        id: id,
        title: title,
        createdAt: createdAt,
        motif: motif,
        deletedAt: at,
      );

  Drawing restored() => Drawing(
        id: id,
        title: title,
        createdAt: createdAt,
        motif: motif,
      );
}

/// A built-in guide the library offers for tracing.
@immutable
class GuideTemplate {
  const GuideTemplate({required this.id, required this.title, required this.motif});

  final String id;
  final String title;
  final GuideMotif motif;

  GuideSource get guide => GuideSource.motif(title: title, motif: motif);
}
