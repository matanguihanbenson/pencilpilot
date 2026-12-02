import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user_preferences.dart';
import '../storage/debounced_writer.dart';
import '../storage/user_preferences_store.dart';

/// The preferences read from the store before the first frame, overridden by
/// `main` (D-078).
final restoredUserPreferencesProvider =
    Provider<UserPreferences>((ref) => const UserPreferences());

final userPreferencesProvider =
    NotifierProvider<UserPreferencesController, UserPreferences>(UserPreferencesController.new);

class UserPreferencesController extends Notifier<UserPreferences> {
  /// The same working range the trace session clamps opacity to (D-030).
  static const minOpacity = 0.05;
  static const maxOpacity = 1.0;

  final _writer = DebouncedWriter();

  /// The last write, so a test or a caller that must not lose the setting can
  /// wait for it.
  Future<void> get saved => _writer.saved;

  @override
  UserPreferences build() {
    ref.onDispose(_writer.dispose);

    final restored = ref.watch(restoredUserPreferencesProvider);
    return UserPreferences(
      defaultOpacity: restored.defaultOpacity.clamp(minOpacity, maxOpacity).toDouble(),
      startWithGrid: restored.startWithGrid,
    );
  }

  void setDefaultOpacity(double value) {
    state = state.copyWith(defaultOpacity: value.clamp(minOpacity, maxOpacity).toDouble());
    _persistSoon();
  }

  void setStartWithGrid(bool value) {
    state = state.copyWith(startWithGrid: value);
    _persistSoon();
  }

  /// Writes now: a drag that has settled, or a caller that needs the value on
  /// disk before it continues.
  Future<void> flush() => _writer.flush(() => _store().write(state));

  void _persistSoon() {
    final snapshot = state;
    _writer.schedule(() => _store().write(snapshot));
  }

  UserPreferencesStore _store() => ref.read(userPreferencesStoreProvider);
}
