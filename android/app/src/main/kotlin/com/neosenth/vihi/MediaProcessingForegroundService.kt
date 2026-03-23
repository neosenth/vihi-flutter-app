package com.neosenth.vihi

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.Service
import android.content.Context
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

        /**
         * Ensures the notification channel exists. Call before notify() so notifications
         * display even if the service has not started yet (e.g. early progress updates).
         */
        @JvmStatic
        fun ensureChannel(context: Context) {
            if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
            val nm = context.getSystemService(NotificationManager::class.java)
            val existing = nm?.getNotificationChannel(CHANNEL_ID)
            if (existing != null) return
            val channel = NotificationChannel(
                CHANNEL_ID,
                "Media Processing",
                NotificationManager.IMPORTANCE_DEFAULT
            ).apply {
                description = "Keeps media processing active in the background."
                setShowBadge(false)
            }
            nm?.createNotificationChannel(channel)
        }

        /**
         * Update the ongoing notification dynamically without requiring `startForegroundService`, 
         * which avoids ForegroundServiceStartNotAllowedException on Android 12+ if the app is in background.
         */
        @JvmStatic
        fun updateNotificationPhaseAndProgress(context: Context, phase: String, progress: Int = -1) {
            ensureChannel(context)
            val nm = context.getSystemService(NotificationManager::class.java)
            if (nm != null) {
                val notification = buildNotification(context, phase, progress)
                nm.notify(NOTIFICATION_ID, notification)
            }
        }

        private fun buildNotification(context: Context, phase: String, progress: Int): Notification {
            val (title, text) = when (phase) {
                "uploading" -> "Uploading" to "Uploading your media. Please keep the app open."
                "processing_with_ai" -> "Processing" to "Processing your video with AI. Please keep the app open."
                "chat_media" -> "Uploading..." to "Uploading your media. Please keep the app open."
                "video_processing" -> "Processing" to "Your posted video is being processed. Please wait."
                "compressing" -> "Compressing" to "Compressing your media..."
                "ai_preview_export" -> "Preparing" to "Preparing video for AI analysis. Please keep the app open."
                "exporting" -> "Exporting" to "Processing your video. Please keep the app open."
                else -> "Exporting" to "Processing your video. Please keep the app open."
            }

            val builder = NotificationCompat.Builder(context, CHANNEL_ID)
                .setSmallIcon(R.mipmap.ic_launcher)
                .setContentTitle(title)
                .setContentText(text)
                .setOngoing(true)
                .setOnlyAlertOnce(true)
                .setPriority(NotificationCompat.PRIORITY_DEFAULT)

            if (progress in 0..100) {
                builder.setProgress(100, progress, false)
            } else {
                builder.setProgress(0, 0, true) // Indeterminate
            }

            return builder.build()
        }
    }

    private var currentPhase: String = "exporting"

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val phase = intent?.getStringExtra(EXTRA_PHASE)
        if (phase != null) {
            currentPhase = phase
        }

        ensureChannel(this)
        val notification = buildNotification(this, currentPhase, -1)
        
        // Determine the correct Foreground Service Type based on API level and task type
        val fgsType = if (Build.VERSION.SDK_INT >= 34) { // Android 14+ (UPSIDE_DOWN_CAKE)
            if (currentPhase == "uploading") {
                ServiceInfo.FOREGROUND_SERVICE_TYPE_DATA_SYNC
            } else {
                1073741824 // FOREGROUND_SERVICE_TYPE_SPECIAL_USE (Added in API 34)
            }
        } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            ServiceInfo.FOREGROUND_SERVICE_TYPE_DATA_SYNC // fallback for older Androids
        } else {
            0
        }
        
        ServiceCompat.startForeground(this, NOTIFICATION_ID, notification, fgsType)
        return START_NOT_STICKY
    }

}
