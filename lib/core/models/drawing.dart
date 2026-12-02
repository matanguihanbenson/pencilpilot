import 'package:flutter/foundation.dart';

import 'guide_source.dart';

/// A saved drawing. Soft delete is a timestamp as rules.md section 6 requires,
/// so a delete can be undone and a restore brings the record back unchanged.
///
/// The record is what the drawing store serialises (D-077), so the model and its
/// stored form are written together and cannot drift.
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

  Map<String, Object?> toJson() => <String, Object?>{
        'id': id,
        'title': title,
        'createdAt': createdAt.toIso8601String(),
        'motif': motif?.name,
        'deletedAt': deletedAt?.toIso8601String(),
      };

  /// Null for anything that is not a whole drawing, so one damaged record costs
  /// that record rather than the whole library.
  static Drawing? tryFromJson(Object? raw) {
    if (raw is! Map) return null;

    final id = raw['id'];
    final title = raw['title'];
    final createdAt = raw['createdAt'];
    if (id is! String || title is! String || createdAt is! String) return null;

    final created = DateTime.tryParse(createdAt);
    if (created == null) return null;

    final motifName = raw['motif'];
    final deletedAt = raw['deletedAt'];
    final motifs = GuideMotif.values.where((motif) => motif.name == motifName);

    return Drawing(
      id: id,
      title: title,
      createdAt: created,
      motif: motifs.isEmpty ? null : motifs.first,
      deletedAt: deletedAt is String ? DateTime.tryParse(deletedAt) : null,
    );
  }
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
