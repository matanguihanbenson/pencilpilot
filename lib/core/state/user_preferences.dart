import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Local settings. They are held in memory because the store is chosen with the
/// storage decision (D-031); the record is what that store serialises later.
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
}

final userPreferencesProvider =
    NotifierProvider<UserPreferencesController, UserPreferences>(UserPreferencesController.new);

class UserPreferencesController extends Notifier<UserPreferences> {
  /// The same working range the trace session clamps opacity to (D-030).
  static const minOpacity = 0.05;
  static const maxOpacity = 1.0;

  @override
  UserPreferences build() => const UserPreferences();

  void setDefaultOpacity(double value) {
    state = state.copyWith(defaultOpacity: value.clamp(minOpacity, maxOpacity).toDouble());
  }

  void setStartWithGrid(bool value) => state = state.copyWith(startWithGrid: value);
}
