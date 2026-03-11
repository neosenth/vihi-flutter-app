package com.neosenth.vihi

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.Service
import android.content.Intent
import android.os.Build
import android.os.IBinder
import androidx.core.app.NotificationCompat

class MediaProcessingForegroundService : Service() {
    companion object {
        const val CHANNEL_ID = "video_export_channel"
        const val NOTIFICATION_ID = 70921
        const val EXTRA_PHASE = "phase"
        const val ACTION_UPDATE_PHASE = "com.neosenth.vihi.UPDATE_PHASE"
    }

    private var currentPhase: String = "exporting"

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val phase = intent?.getStringExtra(EXTRA_PHASE)
        if (phase != null) {
            currentPhase = phase
        }

        ensureChannel()
        startForeground(NOTIFICATION_ID, buildNotification())
        return START_NOT_STICKY
    }

    private fun ensureChannel() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val nm = getSystemService(NotificationManager::class.java)
        val existing = nm.getNotificationChannel(CHANNEL_ID)
        if (existing != null) return
        val channel = NotificationChannel(
            CHANNEL_ID,
            "Media Processing",
            NotificationManager.IMPORTANCE_LOW
        ).apply {
            description = "Keeps media processing active in the background."
            setShowBadge(false)
        }
        nm.createNotificationChannel(channel)
    }

    private fun buildNotification(): Notification {
        val (title, text) = when (currentPhase) {
            "uploading" -> "Uploading" to "Uploading your media. Please keep the app open."
            "processing" -> "Processing" to "Processing your video on the server..."
            "compressing" -> "Compressing" to "Compressing your media..."
            else -> "Exporting" to "Processing your video. Please keep the app open."
        }

        return NotificationCompat.Builder(this, CHANNEL_ID)
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentTitle(title)
            .setContentText(text)
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setPriority(NotificationCompat.PRIORITY_LOW)
            .build()
    }
}
