package com.kangleiinnovations.aireply

import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Intent
import android.os.Build
import android.os.IBinder
import androidx.core.app.NotificationCompat
import io.flutter.Log

/**
 * Foreground service that keeps the app running persistently in the background.
 * This service maintains a low-importance notification and ensures the
 * NotificationListenerService remains active.
 */
class ForegroundBridgeService : Service() {

    companion object {
        private const val TAG = "AIReply_ForegroundService"
        private const val CHANNEL_ID = "aireply_foreground_service"
        private const val NOTIFICATION_ID = 1002

        /** Set to false by MainActivity when user intentionally stops the service */
        var shouldRestart: Boolean = true
    }

    override fun onCreate() {
        super.onCreate()
        Log.i(TAG, "ForegroundBridgeService created")
        createNotificationChannel()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            startForeground(
                NOTIFICATION_ID,
                createNotification(),
                android.content.pm.ServiceInfo.FOREGROUND_SERVICE_TYPE_DATA_SYNC
            )
        } else {
            startForeground(NOTIFICATION_ID, createNotification())
        }
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        Log.i(TAG, "ForegroundBridgeService onStartCommand")
        return START_STICKY
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onDestroy() {
        super.onDestroy()
        Log.i(TAG, "ForegroundBridgeService destroyed")

        // Only restart if the app was not intentionally stopped
        if (shouldRestart) {
            val restartIntent = Intent(this, ForegroundBridgeService::class.java)
            restartIntent.action = "com.kangleiinnovations.aireply.FOREGROUND_SERVICE"
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                startForegroundService(restartIntent)
            } else {
                startService(restartIntent)
            }
        }
    }

    private fun createNotificationChannel() {
        val channel = NotificationChannel(
            CHANNEL_ID,
            "AI Reply Background Service",
            NotificationManager.IMPORTANCE_LOW
        ).apply {
            description = "Required for persistent background operation"
            setShowBadge(false)
        }
        val manager = getSystemService(NotificationManager::class.java)
        manager.createNotificationChannel(channel)
    }

    private fun createNotification() = NotificationCompat.Builder(this, CHANNEL_ID)
        .setContentTitle("AI Reply")
        .setContentText("Monitoring messages for auto-reply")
        .setSmallIcon(android.R.drawable.ic_dialog_info)
        .setContentIntent(
            PendingIntent.getActivity(
                this,
                0,
                Intent(this, MainActivity::class.java),
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
        )
        .setOngoing(true)
        .setPriority(NotificationCompat.PRIORITY_LOW)
        .build()
}
