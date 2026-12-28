package com.raf.raf

import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val brightnessChannel = "com.raf.raf/brightness"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, brightnessChannel)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getBrightness" -> {
                        val lp = window.attributes
                        val current = if (lp.screenBrightness >= 0f) {
                            lp.screenBrightness.toDouble()
                        } else {
                            try {
                                val sys = Settings.System.getInt(
                                    contentResolver,
                                    Settings.System.SCREEN_BRIGHTNESS
                                )
                                (sys / 255.0).coerceIn(0.05, 1.0)
                            } catch (_: Exception) {
                                0.5
                            }
                        }
                        result.success(current)
                    }
                    "setBrightness" -> {
                        val value = (call.argument<Double>("value") ?: 0.5)
                            .toFloat()
                            .coerceIn(0.01f, 1.0f)
                        runOnUiThread {
                            val lp = window.attributes
                            lp.screenBrightness = value
                            window.attributes = lp
                        }
                        result.success(null)
                    }
                    "resetBrightness" -> {
                        runOnUiThread {
                            val lp = window.attributes
                            lp.screenBrightness = -1.0f
                            window.attributes = lp
                        }
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
