/// The only place unfinished work is gated. A flag is deleted in the change
/// that ships its feature, so this map stays short (spec Section 11).
abstract final class FeatureFlags {
  static const Map<String, bool> _flags = <String, bool>{};

  static bool isEnabled(String key) => _flags[key] ?? false;

  static Iterable<String> get keys => _flags.keys;
}
