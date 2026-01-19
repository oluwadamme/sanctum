package com.example.sanctum

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.util.Log

/**
 * Receiver that triggers when device boots to ensure our service can restart.
 */
class BootReceiver : BroadcastReceiver() {
    
    companion object {
        private const val TAG = "SanctumBootReceiver"
    }

    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == Intent.ACTION_BOOT_COMPLETED) {
            Log.d(TAG, "Boot completed - Sanctum ready")
            // The AccessibilityService will be started by the system if enabled
            // We just log here for debugging purposes
        }
    }
}
