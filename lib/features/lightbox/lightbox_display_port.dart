/// The screen settings paper-tracing mode needs: the display at full brightness
/// and the device kept awake while it is open.
///
/// The same shape as the camera and photo picker ports (D-035): the screen
/// depends on this interface, so a widget test never touches a platform channel
/// and the settings can be faked without changing the UI.
abstract interface class LightboxDisplayPort {
  /// Full brightness and no sleep timer, remembering what the brightness was.
  Future<void> enter();

  /// Puts the screen back the way it was. Safe to call when nothing was entered.
  Future<void> exit();
}
