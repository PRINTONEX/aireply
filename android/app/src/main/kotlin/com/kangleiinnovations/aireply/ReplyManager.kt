package com.kangleiinnovations.aireply

import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Bundle
import io.flutter.Log

/**
 * Manages sending replies to notifications using Android's RemoteInput mechanism.
 * Uses the official NotificationListenerService API - no accessibility services.
 */
object ReplyManager {

    private const val TAG = "AIReply_ReplyManager"

    /**
     * Sends a reply to a notification using RemoteInput.
     *
     * @param context The application context
     * @param notificationKey The key of the notification to reply to
     * @param replyText The AI-generated reply text
     * @return true if the reply was sent successfully, false otherwise
     */
    fun sendReply(context: Context, notificationKey: String, replyText: String): Boolean {
        return try {
            val notificationService = NotificationService.instance
            if (notificationService == null) {
                Log.w(TAG, "NotificationService instance is null. Cannot send reply.")
                return false
            }

            val activeNotifications = notificationService.activeNotifications ?: run {
                Log.w(TAG, "Active notifications array is null")
                return false
            }

            val targetNotification = activeNotifications.find { it.key == notificationKey }
                ?: activeNotifications.find { it.key.contains(notificationKey) }

            if (targetNotification == null) {
                Log.w(TAG, "Notification not found for key: $notificationKey")
                return false
            }

            val notification = targetNotification.notification
            val actions = notification.actions ?: run {
                Log.w(TAG, "No actions available on notification")
                return false
            }

            // Find the action that has a RemoteInput
            for (action in actions) {
                val remoteInputs = action.remoteInputs ?: continue
                if (remoteInputs.isEmpty()) continue

                val remoteInput = remoteInputs[0]
                // Get the PendingIntent from the action
                val actionIntent = action.actionIntent ?: continue

                // Create the result bundle with the reply text
                val resultBundle = Bundle().apply {
                    putString(remoteInput.resultKey, replyText)
                }

                // Create a fill-in Intent and add the RemoteInput results to it.
                // The addResultsToIntent() takes an Intent (not PendingIntent) as
                // the second parameter - this is the fill-in intent that will be
                // used when we send the PendingIntent.
                val replyIntent = Intent()
                android.app.RemoteInput.addResultsToIntent(
                    arrayOf(remoteInput),
                    replyIntent,
                    resultBundle
                )

                // Send the reply via IntentSender with the fill-in Intent.
                // IntentSender.sendIntent() is the underlying mechanism for
                // PendingIntent.send(), available in all API levels.
                actionIntent.intentSender.sendIntent(context, 0, replyIntent, null, null)

                Log.i(TAG, "Reply sent successfully to notification: $notificationKey")
                return true
            }

            Log.w(TAG, "No RemoteInput action found for notification")
            false
        } catch (e: Exception) {
            Log.e(TAG, "Error sending reply: ${e.message}")
            false
        }
    }

    /**
     * Checks if a notification supports direct reply.
     */
    fun supportsDirectReply(notificationKey: String, context: Context): Boolean {
        return try {
            val notificationService = NotificationService.instance ?: return false
            val activeNotifications = notificationService.activeNotifications ?: return false

            val targetNotification = activeNotifications.find { it.key == notificationKey }

            if (targetNotification == null) return false

            val actions = targetNotification.notification.actions ?: return false
            actions.any { it.remoteInputs?.isNotEmpty() == true }
        } catch (e: Exception) {
            Log.e(TAG, "Error checking direct reply support: ${e.message}")
            false
        }
    }
}
