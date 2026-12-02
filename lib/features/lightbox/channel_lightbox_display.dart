import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/logging/app_log.dart';
import 'lightbox_display_port.dart';

/// Overridden with a fake in tests.
final lightboxDisplayProvider =
    Provider<LightboxDisplayPort>((ref) => const ChannelLightboxDisplay());

/// The one adapter over the window settings paper-tracing mode changes.
///
/// Brightness and the sleep timer are window properties rather than Flutter
/// ones, so they are reached through one small channel instead of a plugin
/// dependency (D-072). Neither needs a permission: the brightness override
/// applies to this app's own window and is restored when the mode closes.
///
/// Where no implementation exists (iOS, web, an older build, a widget test) the
/// call resolves to nothing: the mode still shows the outline and exits, it just
/// cannot hold the screen bright.
class ChannelLightboxDisplay implements LightboxDisplayPort {
  const ChannelLightboxDisplay();

  static const _channel = MethodChannel('pencilpilot/display');

  @override
  Future<void> enter() => _call('enterLightbox');

  @override
  Future<void> exit() => _call('exitLightbox');

  Future<void> _call(String method) async {
    try {
      await _channel.invokeMethod<void>(method);
    } on MissingPluginException {
      // No native side on this target; the outline is still shown.
    } on PlatformException catch (error) {
      // Nothing the user can act on: the outline is still shown, the screen
      // just cannot be held bright or awake (D-072).
      AppLog.info('display_$method refused: $error');
    }
  }
}
