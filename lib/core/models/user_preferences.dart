import 'package:flutter/foundation.dart';

/// Local tracing settings. Kept as a record so the controller, the store and its
/// stored form share one shape (D-078).
@immutable
class UserPreferences {
  const UserPreferences({this.defaultOpacity = 0.5, this.startWithGrid = false});

  final double defaultOpacity;
  final bool startWithGrid;

  UserPreferences copyWith({double? defaultOpacity, bool? startWithGrid}) {
    return UserPreferences(
      defaultOpacity: defaultOpacity ?? this.defaultOpacity,
      startWithGrid: startWithGrid ?? this.startWithGrid,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
        'defaultOpacity': defaultOpacity,
        'startWithGrid': startWithGrid,
      };

  /// Null only when the record is not an object at all. A missing field falls
  /// back to its default, and the controller clamps the opacity range, so a
  /// record from an older or damaged write cannot break a slider.
  static UserPreferences? tryFromJson(Object? raw) {
    if (raw is! Map) return null;

    final opacity = raw['defaultOpacity'];
    final grid = raw['startWithGrid'];

    return UserPreferences(
      defaultOpacity: opacity is num ? opacity.toDouble() : 0.5,
      startWithGrid: grid is bool ? grid : false,
    );
  }
}
