package com.neosenth.vihi

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.Service
import android.content.Intent
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.IBinder
import androidx.core.app.NotificationCompat
import androidx.core.app.ServiceCompat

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
        val notification = buildNotification()
        // Android 14+ requires foregroundServiceType; API 30+ supports it for dataSync.
        val fgsType = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            ServiceInfo.FOREGROUND_SERVICE_TYPE_DATA_SYNC
        } else {
            0
        }
        ServiceCompat.startForeground(this, NOTIFICATION_ID, notification, fgsType)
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
            NotificationManager.IMPORTANCE_DEFAULT
        ).apply {
            description = "Keeps media processing active in the background."
            setShowBadge(false)
        }
        nm.createNotificationChannel(channel)
    }

    private fun buildNotification(): Notification {
        val (title, text) = when (currentPhase) {
            "uploading" -> "Uploading" to "Uploading your media. Please keep the app open."
            "ai_processing" -> "Processing" to "AI is analysing at your video. Please keep the app open"
            "video_processing" -> "Processing" to "Your posted video is being processed. Please wait."
            "compressing" -> "Compressing" to "Compressing your media..."
            else -> "Exporting" to "Processing your video. Please keep the app open."
        }

        return NotificationCompat.Builder(this, CHANNEL_ID)
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentTitle(title)
            .setContentText(text)
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setPriority(NotificationCompat.PRIORITY_DEFAULT)
            .build()
    }
}
