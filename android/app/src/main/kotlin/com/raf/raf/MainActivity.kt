package com.raf.raf

import android.content.Context
import android.content.Intent
import android.media.AudioManager
import android.net.wifi.WifiManager
import android.os.Build
import android.os.PowerManager
import android.provider.Settings
import android.view.KeyEvent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import kotlin.math.roundToInt

class MainActivity : FlutterActivity() {
    private val playerControlChannelName = "com.raf.raf/brightness"
    private var playerControlChannel: MethodChannel? = null
    private var interceptVolumeKeys: Boolean = false
    private var lockedBrightness: Float? = null
    private var wifiLock: WifiManager.WifiLock? = null
    private var cpuWakeLock: PowerManager.WakeLock? = null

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
                    lockedBrightness = value
                    applyLockedBrightness()
                    result.success(null)
                }
                "resetBrightness" -> {
                    lockedBrightness = null
                    runOnUiThread {
                        val lp = window.attributes
                        lp.screenBrightness = -1.0f
                        window.attributes = lp
                    }
                    result.success(null)
                }
                "getSystemVolume" -> {
                    val am = getSystemService(Context.AUDIO_SERVICE) as? AudioManager
                    if (am != null) {
                        val cur = am.getStreamVolume(AudioManager.STREAM_MUSIC)
                        val max = am.getStreamMaxVolume(AudioManager.STREAM_MUSIC).coerceAtLeast(1)
                        result.success((cur.toDouble() / max.toDouble()) * 100.0)
                    } else {
                        result.success(80.0)
                    }
                }
                "setSystemVolume" -> {
                    val pct = (call.argument<Double>("value") ?: 100.0).coerceIn(0.0, 100.0)
                    val am = getSystemService(Context.AUDIO_SERVICE) as? AudioManager
                    if (am != null) {
                        val max = am.getStreamMaxVolume(AudioManager.STREAM_MUSIC).coerceAtLeast(1)
                        val target = ((pct / 100.0) * max).roundToInt().coerceIn(0, max)
                        // flags = 0 keeps Android's system volume HUD completely hidden
                        am.setStreamVolume(AudioManager.STREAM_MUSIC, target, 0)
                    }
                    result.success(null)
                }
                "setPlayerActive" -> {
                    interceptVolumeKeys = call.argument<Boolean>("active") ?: false
                    if (!interceptVolumeKeys) {
                        lockedBrightness = null
                    }
                    result.success(null)
                }
                "setTransferLock" -> {
                    val active = call.argument<Boolean>("active") ?: false
                    setHighPerfTransferLock(active)
                    result.success(null)
                }
                "startTransferService" -> {
                    val title = call.argument<String>("title") ?: "Cinesoft"
                    val subtitle = call.argument<String>("subtitle") ?: ""
                    val intent = Intent(this, TransferForegroundService::class.java).apply {
                        action = TransferForegroundService.ACTION_START
                        putExtra(TransferForegroundService.EXTRA_TITLE, title)
                        putExtra(TransferForegroundService.EXTRA_SUBTITLE, subtitle)
                    }
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                        startForegroundService(intent)
                    } else {
                        startService(intent)
                    }
                    result.success(null)
                }
                "updateTransferNotification" -> {
                    val title = call.argument<String>("title") ?: "Cinesoft"
                    val subtitle = call.argument<String>("subtitle") ?: ""
                    val progress = call.argument<Int>("progress") ?: 0
                    val intent = Intent(this, TransferForegroundService::class.java).apply {
                        action = TransferForegroundService.ACTION_UPDATE
                        putExtra(TransferForegroundService.EXTRA_TITLE, title)
                        putExtra(TransferForegroundService.EXTRA_SUBTITLE, subtitle)
                        putExtra(TransferForegroundService.EXTRA_PROGRESS, progress)
                    }
                    startService(intent)
                    result.success(null)
                }
                "stopTransferService" -> {
                    val completedTitle = call.argument<String>("completedTitle")
                    val intent = Intent(this, TransferForegroundService::class.java).apply {
                        action = TransferForegroundService.ACTION_STOP
                        if (completedTitle != null) {
                            putExtra(TransferForegroundService.EXTRA_COMPLETED_TITLE, completedTitle)
                        }
                    }
                    startService(intent)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun applyLockedBrightness() {
        val value = lockedBrightness ?: return
        runOnUiThread {
            val lp = window.attributes
            lp.screenBrightness = value
            window.attributes = lp
        }
    }

    override fun onResume() {
        super.onResume()
        if (interceptVolumeKeys) {
            applyLockedBrightness()
        }
    }

    override fun onWindowFocusChanged(hasFocus: Boolean) {
        super.onWindowFocusChanged(hasFocus)
        // Re-enforce player brightness immediately whenever system notification shade closes
        if (hasFocus && interceptVolumeKeys) {
            applyLockedBrightness()
        }
    }

    @Suppress("DEPRECATION")
    private fun setHighPerfTransferLock(active: Boolean) {
        try {
            if (active) {
                val wm = applicationContext.getSystemService(Context.WIFI_SERVICE) as? WifiManager
                if (wifiLock == null && wm != null) {
                    val mode = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                        WifiManager.WIFI_MODE_FULL_LOW_LATENCY
                    } else {
                        WifiManager.WIFI_MODE_FULL_HIGH_PERF
                    }
                    wifiLock = wm.createWifiLock(mode, "cinesoft:transfer_wifi").apply {
                        setReferenceCounted(false)
                    }
                }
                if (wifiLock?.isHeld == false) wifiLock?.acquire()

                val pm = applicationContext.getSystemService(Context.POWER_SERVICE) as? PowerManager
                if (cpuWakeLock == null && pm != null) {
                    cpuWakeLock = pm.newWakeLock(
                        PowerManager.PARTIAL_WAKE_LOCK,
                        "cinesoft:transfer_cpu"
                    ).apply {
                        setReferenceCounted(false)
                    }
                }
                if (cpuWakeLock?.isHeld == false) cpuWakeLock?.acquire(60 * 60 * 1000L)
            } else {
                if (wifiLock?.isHeld == true) wifiLock?.release()
                if (cpuWakeLock?.isHeld == true) cpuWakeLock?.release()
            }
        } catch (_: Exception) {
        }
    }

    override fun onDestroy() {
        setHighPerfTransferLock(false)
        super.onDestroy()
    }

    override fun dispatchKeyEvent(event: KeyEvent): Boolean {
        if (interceptVolumeKeys) {
            val code = event.keyCode
            if (code == KeyEvent.KEYCODE_VOLUME_UP || code == KeyEvent.KEYCODE_VOLUME_DOWN) {
                if (event.action == KeyEvent.ACTION_DOWN) {
                    val delta = if (code == KeyEvent.KEYCODE_VOLUME_UP) 10.0 else -10.0
                    playerControlChannel?.invokeMethod("onVolumeKey", delta)
                }
                return true
            }
        }
        return super.dispatchKeyEvent(event)
    }
}
