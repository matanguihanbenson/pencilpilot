package com.pencilpilot.pencilpilot

import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * The only native code in PencilPilot. Paper-tracing mode needs the screen held
 * at full brightness and the device kept awake; both are window settings rather
 * than Flutter ones, so they are reached through one small channel instead of a
 * plugin dependency, and neither needs a permission (D-072).
 */
class MainActivity : FlutterActivity() {
    private var previousBrightness = WindowManager.LayoutParams.BRIGHTNESS_OVERRIDE_NONE

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "pencilpilot/display")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "enterLightbox" -> {
                        previousBrightness = window.attributes.screenBrightness
                        val bright = window.attributes
                        bright.screenBrightness = 1.0f
                        window.attributes = bright
                        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                        result.success(null)
                    }
                    "exitLightbox" -> {
                        val restored = window.attributes
                        restored.screenBrightness = previousBrightness
                        window.attributes = restored
                        window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
