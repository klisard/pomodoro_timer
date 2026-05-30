package com.example.pomodoro_timer

import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import androidx.core.app.NotificationCompat

/**
 * Native Android foreground service that owns the rich Now Bar / lock-screen
 * live-activity notification.
 *
 * It reads timer state from the Flutter SharedPreferences file every second,
 * builds a RemoteViews notification via NowBarManager, and calls
 * startForeground() so the system (and Samsung One UI 7's Now Bar) treats it
 * as a live activity.
 *
 * Started/stopped from MainActivity via the "com.example.pomodoro/now_bar"
 * MethodChannel when the user taps Play / Pause / Stop.
 */
class TimerDisplayService : Service() {

    companion object {
        // Must match kNotifForegroundId and kNotifChannelFg in constants.dart
        const val NOTIF_ID   = 888
        const val CHANNEL_ID = "pomodoro_fg"

        // Shared-prefs keys — Flutter's plugin prefixes all keys with "flutter."
        private const val P_RUNNING       = "flutter.bg_running"
        private const val P_END_TIME      = "flutter.bg_end_time"
        private const val P_MODE          = "flutter.bg_mode"
        private const val P_TASK          = "flutter.bg_task"
        private const val P_TOTAL_SECONDS = "flutter.bg_total_seconds"
        private const val P_COLOR         = "flutter.bg_color"

        // Re-post the rich notification only every N seconds. The notification's
        // own system chronometer counts the time down between posts, so posting
        // every second is unnecessary — it only floods notify(888), which made
        // the One UI 7 Now Bar pill flicker/drop and skipped UI frames.
        private const val RING_REFRESH_SECONDS = 5
    }

    private val handler = Handler(Looper.getMainLooper())
    private lateinit var nowBar: NowBarManager
    private lateinit var prefs: SharedPreferences
    private var tickCount = 0

    override fun onCreate() {
        super.onCreate()
        nowBar = NowBarManager(this)
        // Flutter's shared_preferences_android uses this file name
        prefs = getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        // Post an initial placeholder so startForeground() has a valid notification.
        // mediaPlayback type is required for Samsung One UI 7 Now Bar pill.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            startForeground(NOTIF_ID, buildPlaceholder(), ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PLAYBACK)
        } else {
            startForeground(NOTIF_ID, buildPlaceholder())
        }
        // Remove any pending tick and start fresh
        handler.removeCallbacks(tick)
        tickCount = 0
        handler.post(tick)
        return START_NOT_STICKY   // don't auto-restart if killed — Dart controls lifecycle
    }

    override fun onDestroy() {
        handler.removeCallbacks(tick)
        super.onDestroy()
    }

    override fun onBind(intent: Intent?): IBinder? = null

    // ── Tick runnable ─────────────────────────────────────────────────────────

    private val tick = object : Runnable {
        override fun run() {
            val isRunning = prefs.getBoolean(P_RUNNING, false)
            if (!isRunning) { stopSelf(); return }

            // Flutter stores int/long values as Long in SharedPreferences
            val endTimeMs    = prefs.getLong(P_END_TIME, -1L)
            val totalSeconds = prefs.getLong(P_TOTAL_SECONDS, 1500L).toInt()
            val modeIndex    = prefs.getLong(P_MODE, 0L).toInt()
            val task         = prefs.getString(P_TASK, "") ?: ""
            // Color is 0xFFrrggbb — stored as Long, .toInt() preserves bit-pattern
            val color        = prefs.getLong(P_COLOR, 0xFFE74C3CL).toInt()

            if (endTimeMs < 0L) { stopSelf(); return }

            val secondsLeft = ((endTimeMs - System.currentTimeMillis()) / 1000L)
                .toInt().coerceAtLeast(0)

            val mode  = when (modeIndex) { 1 -> "Short Break"; 2 -> "Long Break"; else -> "Focus" }
            val emoji = when (modeIndex) { 1 -> "☕"; 2 -> "🌴"; else -> "🍅" }

            // The notification's system chronometer ticks down every second on
            // its own; we only re-post periodically to advance the progress ring
            // (and always on the final second). This stops the notify() flood.
            // Use startForeground() to update — it bypasses POST_NOTIFICATIONS
            // permission checks that would silently drop NotificationManager.notify().
            if (tickCount % RING_REFRESH_SECONDS == 0 || secondsLeft == 0) {
                val notif = nowBar.show(secondsLeft, totalSeconds, mode, emoji, task, color)
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                    startForeground(NOTIF_ID, notif, ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PLAYBACK)
                } else {
                    startForeground(NOTIF_ID, notif)
                }
            }
            tickCount++

            if (secondsLeft > 0) handler.postDelayed(this, 1000L) else stopSelf()
        }
    }

    // ── Helpers ───────────────────────────────────────────────────────────────

    /** Plain placeholder used only for the initial startForeground() call. */
    private fun buildPlaceholder() =
        NotificationCompat.Builder(this, CHANNEL_ID)
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentTitle("🍅 Pomodoro Timer")
            .setContentText("Loading…")
            .setOngoing(true)
            .setPriority(NotificationCompat.PRIORITY_LOW)
            .setSilent(true)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .build()
}
