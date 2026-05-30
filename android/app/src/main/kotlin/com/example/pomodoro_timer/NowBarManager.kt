package com.example.pomodoro_timer

import android.app.Notification
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.RectF
import android.widget.RemoteViews
import androidx.core.app.NotificationCompat

/**
 * Manages the rich foreground-service notification that surfaces in
 * Samsung One UI 7's Now Bar.
 *
 * Key design: we target the SAME notification ID (888) and channel
 * ("pomodoro_fg") that flutter_background_service uses for its foreground
 * notification. Calling NotificationManager.notify(888, richNotification)
 * replaces the plain-text placeholder with our custom RemoteViews layout —
 * circular progress ring, countdown, task label — while the foreground-service
 * binding stays intact. Samsung's Now Bar sees this as the running foreground
 * service notification and surfaces it as a live pill on the lock screen.
 *
 * The channel ("pomodoro_fg", IMPORTANCE_LOW) is created before the service
 * starts by NotificationService.init() in Dart — no separate createChannel()
 * needed here.
 */
class NowBarManager(private val context: Context) {

    companion object {
        // Must match kNotifForegroundId and kNotifChannelFg in constants.dart
        const val NOTIF_ID   = 888
        const val CHANNEL_ID = "pomodoro_fg"
    }

    private var cachedMode  = "Focus"
    private var cachedEmoji = "🍅"
    private var cachedTask  = ""

    // ── Public API ────────────────────────────────────────────────────────────

    fun show(
        secondsLeft: Int,
        totalSeconds: Int,
        mode: String,
        emoji: String,
        task: String,
        color: Int
    ): Notification {
        cachedMode  = mode
        cachedEmoji = emoji
        cachedTask  = task
        return build(secondsLeft, totalSeconds, color)
    }

    fun update(secondsLeft: Int, totalSeconds: Int, color: Int): Notification =
        build(secondsLeft, totalSeconds, color)

    // ── Notification builder ──────────────────────────────────────────────────

    fun build(secondsLeft: Int, totalSeconds: Int, color: Int): Notification {
        val progress = if (totalSeconds > 0) secondsLeft.toFloat() / totalSeconds else 0f
        val label    = "$cachedEmoji $cachedMode"
        val taskText = if (cachedTask.isBlank()) "Stay focused!" else cachedTask

        // Tap → bring app to foreground
        val tapPi = PendingIntent.getActivity(
            context, 0,
            Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP
            },
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        // Compact custom view — shown collapsed in the shade and in Samsung Now Bar pill
        val compact = RemoteViews(context.packageName, R.layout.notif_now_bar_compact).apply {
            setImageViewBitmap(R.id.iv_compact_ring, ring(progress, color, 40))
            setTextViewText(R.id.tv_compact_label, label)
            setTextViewText(R.id.tv_compact_time, fmt(secondsLeft))
        }

        // Expanded custom view — shown when notification is expanded in the shade
        val expanded = RemoteViews(context.packageName, R.layout.notif_now_bar_expanded).apply {
            setImageViewBitmap(R.id.iv_exp_ring, ring(progress, color, 64))
            setTextViewText(R.id.tv_exp_mode, label)
            setTextViewText(R.id.tv_exp_task, taskText)
            setTextViewText(R.id.tv_exp_time, fmt(secondsLeft))
            setProgressBar(R.id.pb_exp_linear, totalSeconds, totalSeconds - secondsLeft, false)
        }

        // End time in epoch ms — used by the system chronometer for countdown
        val endAtMs = System.currentTimeMillis() + secondsLeft * 1000L

        // setCustomContentView drives the Samsung Now Bar pill (compact view).
        // setCustomBigContentView gives the rich expanded view in the shade.
        return NotificationCompat.Builder(context, CHANNEL_ID)
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentTitle(label)
            .setContentText(taskText)
            .setCustomContentView(compact)
            .setCustomBigContentView(expanded)
            .setStyle(NotificationCompat.DecoratedCustomViewStyle())
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setContentIntent(tapPi)
            .setColor(color)
            .setPriority(NotificationCompat.PRIORITY_LOW)
            .setSilent(true)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .setCategory(NotificationCompat.CATEGORY_STOPWATCH)
            .setWhen(endAtMs)
            .setUsesChronometer(true)
            .setChronometerCountDown(true)
            .setShowWhen(true)
            .build()
    }

    // ── Circular ring bitmap ──────────────────────────────────────────────────

    private fun ring(progress: Float, color: Int, dp: Int): Bitmap {
        val density = context.resources.displayMetrics.density
        val size    = (dp * density).toInt().coerceAtLeast(1)
        val stroke  = 5f * density
        val bmp     = Bitmap.createBitmap(size, size, Bitmap.Config.ARGB_8888)
        val canvas  = Canvas(bmp)

        val bgPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            this.color = Color.WHITE
            alpha      = 38
            style      = Paint.Style.STROKE
            strokeWidth = stroke
        }
        val fgPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            this.color  = color
            style       = Paint.Style.STROKE
            strokeWidth = stroke
            strokeCap   = Paint.Cap.ROUND
        }

        val cx  = size / 2f
        val rad = cx - stroke
        canvas.drawCircle(cx, cx, rad, bgPaint)
        if (progress > 0f) {
            val oval = RectF(stroke, stroke, size - stroke, size - stroke)
            canvas.drawArc(oval, -90f, 360f * progress.coerceIn(0f, 1f), false, fgPaint)
        }
        return bmp
    }

    private fun fmt(s: Int) =
        "${(s / 60).toString().padStart(2, '0')}:${(s % 60).toString().padStart(2, '0')}"
}
