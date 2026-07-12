package com.kangleiinnovations.aireply

import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Intent
import android.os.Build
import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification
import androidx.core.app.NotificationCompat
import io.flutter.Log

/**
 * NotificationListenerService that monitors messaging notifications and
 * forwards them to registered listeners (like MainActivity).
 *
 * Uses a simplified listener pattern - the MainActivity owns the FlutterEngine
 * and registers itself as a listener to receive notification events.
 */
class NotificationService : NotificationListenerService() {

    companion object {
        private const val TAG = "AIReply_Notification"
        private const val FOREGROUND_CHANNEL_ID = "aireply_foreground"
        private const val FOREGROUND_NOTIFICATION_ID = 1001

        private val _listeners = mutableListOf<NotificationListener>()
        private val processedNotifications = mutableSetOf<String>()

        @JvmStatic
        var instance: NotificationService? = null
            private set

        fun addListener(listener: NotificationListener) {
            _listeners.add(listener)
        }

        fun removeListener(listener: NotificationListener) {
            _listeners.remove(listener)
        }

        fun getListeners(): List<NotificationListener> = _listeners.toList()
    }

    interface NotificationListener {
        fun onNotificationReceived(
            key: String,
            packageName: String,
            appName: String,
            sender: String,
            message: String,
            timestamp: Long,
            conversationTitle: String,
            hasDirectReply: Boolean,
            remoteInputKey: String
        )
    }

    override fun onCreate() {
        super.onCreate()
        instance = this
        Log.i(TAG, "NotificationService created")
        createForegroundNotificationChannel()
        startForegroundService()
    }

    override fun onDestroy() {
        if (instance == this) {
            instance = null
        }
        super.onDestroy()
    }

    override fun onListenerConnected() {
        super.onListenerConnected()
        instance = this
        Log.i(TAG, "NotificationService listener connected")
    }

    override fun onListenerDisconnected() {
        if (instance == this) {
            instance = null
        }
        Log.i(TAG, "NotificationService listener disconnected")
        super.onListenerDisconnected()
    }

    private fun createForegroundNotificationChannel() {
        val channel = NotificationChannel(
            FOREGROUND_CHANNEL_ID,
            "AI Reply Service",
            NotificationManager.IMPORTANCE_LOW
        ).apply {
            description = "Keeps AI Reply running in background"
            setShowBadge(false)
        }
        val manager = getSystemService(NotificationManager::class.java)
        manager.createNotificationChannel(channel)
    }

    private fun startForegroundService() {
        val pendingIntent = PendingIntent.getActivity(
            this,
            0,
            Intent(this, MainActivity::class.java),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        val notification = NotificationCompat.Builder(this, FOREGROUND_CHANNEL_ID)
            .setContentTitle("AI Reply Active")
            .setContentText("Monitoring notifications for auto-reply")
            .setSmallIcon(android.R.drawable.ic_dialog_info)
            .setContentIntent(pendingIntent)
            .setOngoing(true)
            .build()

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            startForeground(
                FOREGROUND_NOTIFICATION_ID,
                notification,
                android.content.pm.ServiceInfo.FOREGROUND_SERVICE_TYPE_DATA_SYNC
            )
        } else {
            startForeground(FOREGROUND_NOTIFICATION_ID, notification)
        }
    }

    override fun onNotificationPosted(sbn: StatusBarNotification) {
        try {
            val packageName = sbn.packageName
            val key = sbn.key

            if (processedNotifications.contains(key)) return
            processedNotifications.add(key)

            if (processedNotifications.size > 500) {
                processedNotifications.clear()
                processedNotifications.add(key)
            }

            if (!isSupportedApp(packageName)) return

            val extras = sbn.notification.extras ?: return
            val title = extras.getString(android.app.Notification.EXTRA_TITLE) ?: "Unknown"
            val text = extras.getCharSequence(android.app.Notification.EXTRA_TEXT)?.toString() ?: ""
            val conversationTitle = extras.getString(android.app.Notification.EXTRA_SUB_TEXT) ?: title

            if (text.isEmpty()) return

            val hasRemoteInput = hasDirectReply(sbn)
            val remoteInputKey = extractRemoteInputKey(sbn)

            Log.d(TAG, "Notification received from $packageName: $title - $text")

            for (listener in _listeners) {
                try {
                    listener.onNotificationReceived(
                        key = key,
                        packageName = packageName,
                        appName = getAppName(packageName),
                        sender = title,
                        message = text,
                        timestamp = sbn.postTime,
                        conversationTitle = conversationTitle,
                        hasDirectReply = hasRemoteInput,
                        remoteInputKey = remoteInputKey
                    )
                } catch (e: Exception) {
                    Log.e(TAG, "Listener error: ${e.message}")
                }
            }
        } catch (e: Exception) {
            Log.e(TAG, "Error processing notification: ${e.message}")
        }
    }

    override fun onNotificationRemoved(sbn: StatusBarNotification?) {
        sbn?.let {
            processedNotifications.remove(it.key)
        }
    }

    private fun isSupportedApp(packageName: String): Boolean {
        return packageName.startsWith("com.whatsapp.w4b") ||
               packageName.startsWith("com.whatsapp") ||
               packageName.startsWith("com.google.android.apps.messaging") ||
               packageName.startsWith("org.telegram.messenger") ||
               packageName.startsWith("com.facebook.orca") ||
               packageName.startsWith("com.instagram.android") ||
               packageName.startsWith("com.slack") ||
               packageName.startsWith("com.discord") ||
               packageName.startsWith("com.twitter.android") ||
               packageName.startsWith("com.android.mms") ||
               packageName.startsWith("com.google.android.carrier")
    }

    private fun getAppName(packageName: String): String {
        return when {
            packageName.startsWith("com.whatsapp.w4b") -> "WhatsApp Business"
            packageName.startsWith("com.whatsapp") -> "WhatsApp"
            packageName.startsWith("com.google.android.apps.messaging") -> "Messages"
            packageName.startsWith("org.telegram.messenger") -> "Telegram"
            packageName.startsWith("com.facebook.orca") -> "Messenger"
            packageName.startsWith("com.instagram.android") -> "Instagram"
            packageName.startsWith("com.slack") -> "Slack"
            packageName.startsWith("com.discord") -> "Discord"
            packageName.startsWith("com.twitter.android") -> "X (Twitter)"
            packageName.startsWith("com.android.mms") -> "SMS"
            packageName.startsWith("com.google.android.carrier") -> "Carrier Services"
            else -> packageName
        }
    }

    private fun hasDirectReply(sbn: StatusBarNotification): Boolean {
        val actions = sbn.notification.actions ?: return false
        return actions.any { action ->
            action.remoteInputs?.isNotEmpty() == true
        }
    }

    private fun extractRemoteInputKey(sbn: StatusBarNotification): String {
        val actions = sbn.notification.actions ?: return ""
        for (action in actions) {
            val remoteInputs = action.remoteInputs ?: continue
            if (remoteInputs.isNotEmpty()) {
                return action.title?.toString() ?: ""
            }
        }
        return ""
    }

    private fun dismissNotification(notificationKey: String) {
        try {
            val manager = getSystemService(NOTIFICATION_SERVICE) as NotificationManager
            manager.cancel(notificationKey.hashCode())
        } catch (e: Exception) {
            Log.e(TAG, "Error canceling notification: ${e.message}")
        }
    }
}
