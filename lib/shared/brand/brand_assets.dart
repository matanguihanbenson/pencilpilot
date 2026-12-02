/// The brand artwork the app draws, in one place so a screen never invents a
/// path and a rename is a single edit.
///
/// The mascot is generated from the chosen logo by `tool/make_icons.py`, which
/// also writes the launcher icons from the same source (D-070).
abstract final class BrandAssets {
  static const mascot = 'assets/branding/mascot.png';
}
