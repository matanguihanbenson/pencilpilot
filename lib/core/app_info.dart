/// Facts about this build that a screen may show. Kept here rather than read
/// from the pubspec at runtime, because a package that reports package metadata
/// would be a dependency for one label.
abstract final class AppInfo {
  /// Mirrors the version in `pubspec.yaml`, which is the source of truth.
  static const version = '0.1.0';
}
