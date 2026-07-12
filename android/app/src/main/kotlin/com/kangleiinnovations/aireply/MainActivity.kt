package com.kangleiinnovations.aireply

import android.content.Intent
import android.os.Build
import android.os.Bundle
import android.net.Uri
import android.provider.Settings
import io.flutter.Log
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

/**
 * Main entry point for the Flutter activity.
 *
 * Registers the MethodChannel (for sending replies, settings) and EventChannel
 * (for receiving notifications from the native NotificationService).
 * Acts as the bridge between native Android and Flutter layers.
 */
class MainActivity : FlutterActivity(), NotificationService.NotificationListener {

    companion object {
        private const val TAG = "AIReply_MainActivity"
        private const val CHANNEL_REPLY = "com.kangleiinnovations.aireply/reply"
        private const val CHANNEL_EVENTS = "com.kangleiinnovations.aireply/events"
    }

    private var eventSink: EventChannel.EventSink? = null
    private var flutterEngineRef: FlutterEngine? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        flutterEngineRef = flutterEngine

        // MethodChannel: handle reply, service, and settings commands
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL_REPLY
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "sendReply" -> {
                    val key = call.argument<String>("key") ?: ""
                    val replyText = call.argument<String>("replyText") ?: ""
                    val success = ReplyManager.sendReply(this, key, replyText)
                    result.success(success)
                    if (success) {
                        Log.i(TAG, "Reply sent via MethodChannel: $replyText")
                    } else {
                        Log.w(TAG, "Reply failed via MethodChannel")
                    }
                }
                "dismissNotification" -> {
                    val key = call.argument<String>("key") ?: ""
                    val notificationService = NotificationService.instance
                    if (notificationService != null && key.isNotEmpty()) {
                        try {
                            notificationService.cancelNotification(key)
                            result.success(true)
                            Log.i(TAG, "Notification dismissed successfully: $key")
                        } catch (e: Exception) {
                            Log.e(TAG, "Failed to dismiss notification: ${e.message}")
                            result.success(false)
                        }
                    } else {
                        Log.w(TAG, "NotificationService instance is null or key is empty")
                        result.success(false)
                    }
                }
                "startService" -> {
                    startBackgroundService()
                    result.success(true)
                }
                "stopService" -> {
                    stopBackgroundService()
                    result.success(true)
                }
                "openNotificationListenerSettings" -> {
                    openNotificationListenerSettings()
                    result.success(true)
                }
                "openBatteryOptimizationSettings" -> {
                    openBatteryOptimizationSettings()
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }

        // EventChannel: send notifications to Flutter
        EventChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL_EVENTS
        ).setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                eventSink = events
                Log.i(TAG, "EventChannel listener registered")
            }

            override fun onCancel(arguments: Any?) {
                eventSink = null
                Log.i(TAG, "EventChannel listener cancelled")
            }
        })

        // Register as notification listener
        NotificationService.addListener(this)
        Log.i(TAG, "MainActivity registered as notification listener")
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Start the foreground service when the app launches
        // so it keeps running even if the activity is destroyed
    }

    override fun onDestroy() {
        NotificationService.removeListener(this)
        flutterEngineRef = null
        super.onDestroy()
    }

    override fun onNotificationReceived(
        key: String,
        packageName: String,
        appName: String,
        sender: String,
        message: String,
        timestamp: Long,
        conversationTitle: String,
        hasDirectReply: Boolean,
        remoteInputKey: String
    ) {
        // Forward notification data to Flutter via EventChannel
        try {
            val data = mapOf(
                "key" to key,
                "packageName" to packageName,
                "appName" to appName,
                "sender" to sender,
                "message" to message,
                "timestamp" to timestamp,
                "conversationTitle" to conversationTitle,
                "hasDirectReply" to hasDirectReply.toString(),
                "remoteInputKey" to remoteInputKey
            )

            // Send to Flutter on the main thread
            runOnUiThread {
                try {
                    eventSink?.success(data)
                } catch (e: Exception) {
                    Log.e(TAG, "Error sending to EventChannel: ${e.message}")
                }
            }
        } catch (e: Exception) {
            Log.e(TAG, "Error forwarding notification: ${e.message}")
        }
    }

    private fun startBackgroundService() {
        val intent = Intent(this, ForegroundBridgeService::class.java)
        intent.action = "com.kangleiinnovations.aireply.FOREGROUND_SERVICE"
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            startForegroundService(intent)
        } else {
            startService(intent)
        }
        Log.i(TAG, "Background service start requested")
    }

    private fun stopBackgroundService() {
        val intent = Intent(this, ForegroundBridgeService::class.java)
        stopService(intent)
        Log.i(TAG, "Background service stop requested")
    }

    /**
     * Opens the Android Notification Listener Settings screen so the user
     * can grant the app permission to read notifications.
     */
    private fun openNotificationListenerSettings() {
        try {
            val intent = Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS).apply {
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            }
            // Using applicationContext to avoid needing FLAG_ACTIVITY_NEW_TASK issues
            startActivity(intent)
            Log.i(TAG, "Opened notification listener settings")
        } catch (e: Exception) {
            Log.e(TAG, "Failed to open notification listener settings: ${e.message}")
        }
    }

    /**
     * Opens the Battery Optimization settings screen so the user can
     * exempt the app from battery optimization for reliable background operation.
     */
    private fun openBatteryOptimizationSettings() {
        try {
            val intent = Intent(Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS).apply {
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                data = Uri.parse("package:$packageName")
            }
            startActivity(intent)
            Log.i(TAG, "Opened battery optimization settings")
        } catch (e: Exception) {
            Log.e(TAG, "Failed to open battery optimization settings: ${e.message}")
        }
    }
}
