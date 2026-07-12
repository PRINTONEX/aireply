package com.kangleiinnovations.aireply

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import io.flutter.Log

/**
 * BroadcastReceiver that restarts the foreground service after device reboot.
 * This ensures the notification listener is always running.
 */
class BootReceiver : BroadcastReceiver() {

    companion object {
        private const val TAG = "AIReply_BootReceiver"
    }

    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == Intent.ACTION_BOOT_COMPLETED ||
            intent.action == "android.intent.action.QUICKBOOT_POWERON"
        ) {
            Log.i(TAG, "Device rebooted, starting foreground service")

            try {
                val serviceIntent = Intent(context, ForegroundBridgeService::class.java)
                serviceIntent.action = "com.kangleiinnovations.aireply.FOREGROUND_SERVICE"

                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                    context.startForegroundService(serviceIntent)
                } else {
                    context.startService(serviceIntent)
                }

                Log.i(TAG, "Foreground service start requested after boot")
            } catch (e: Exception) {
                Log.e(TAG, "Failed to start service after boot: ${e.message}")
            }
        }
    }
}
