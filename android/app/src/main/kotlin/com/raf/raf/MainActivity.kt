package com.raf.raf

import android.provider.Settings
import android.view.KeyEvent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val playerControlChannelName = "com.raf.raf/brightness"
    private var playerControlChannel: MethodChannel? = null
    private var interceptVolumeKeys: Boolean = false

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val channel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            playerControlChannelName
        )
        playerControlChannel = channel

        channel.setMethodCallHandler { call, result ->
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
                "setPlayerActive" -> {
                    interceptVolumeKeys = call.argument<Boolean>("active") ?: false
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun dispatchKeyEvent(event: KeyEvent): Boolean {
        if (interceptVolumeKeys) {
            val code = event.keyCode
            if (code == KeyEvent.KEYCODE_VOLUME_UP || code == KeyEvent.KEYCODE_VOLUME_DOWN) {
                if (event.action == KeyEvent.ACTION_DOWN) {
                    val delta = if (code == KeyEvent.KEYCODE_VOLUME_UP) 5.0 else -5.0
                    playerControlChannel?.invokeMethod("onVolumeKey", delta)
                }
                // Consume both DOWN and UP so Android's system volume HUD never opens
                return true
            }
        }
        return super.dispatchKeyEvent(event)
    }
}
