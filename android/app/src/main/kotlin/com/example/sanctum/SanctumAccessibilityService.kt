package com.example.sanctum

import android.accessibilityservice.AccessibilityService
import android.accessibilityservice.AccessibilityServiceInfo
import android.content.Intent
import android.view.accessibility.AccessibilityEvent
import android.util.Log

/**
 * Accessibility Service that monitors app launches and enforces focus mode.
 * When a blocked app is detected, it brings Sanctum back to the foreground.
 */
class SanctumAccessibilityService : AccessibilityService() {

    companion object {
        private const val TAG = "SanctumAccessibility"
        
        // Shared state with MainActivity
        var blockedPackages: MutableSet<String> = mutableSetOf()
        var isMonitoring: Boolean = false
        var onBlockedAppDetected: ((String) -> Unit)? = null
    }

    override fun onServiceConnected() {
        super.onServiceConnected()
        Log.d(TAG, "Accessibility Service connected")
        
        val info = AccessibilityServiceInfo().apply {
            eventTypes = AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED
            feedbackType = AccessibilityServiceInfo.FEEDBACK_GENERIC
            flags = AccessibilityServiceInfo.FLAG_INCLUDE_NOT_IMPORTANT_VIEWS
            notificationTimeout = 100
        }
        serviceInfo = info
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        if (!isMonitoring || event == null) return
        
        if (event.eventType == AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED) {
            val packageName = event.packageName?.toString() ?: return
            
            // Skip our own app
            if (packageName == applicationContext.packageName) return
            
            // Check if this app is blocked
            if (blockedPackages.contains(packageName)) {
                Log.d(TAG, "Blocked app detected: $packageName")
                onBlockedAppDetected?.invoke(packageName)
                
                // Bring Sanctum back to foreground
                bringAppToForeground()
            }
        }
    }

    private fun bringAppToForeground() {
        val intent = Intent(applicationContext, MainActivity::class.java).apply {
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            addFlags(Intent.FLAG_ACTIVITY_REORDER_TO_FRONT)
            addFlags(Intent.FLAG_ACTIVITY_CLEAR_TOP)
            putExtra("blocked_app_detected", true)
        }
        startActivity(intent)
    }

    override fun onInterrupt() {
        Log.d(TAG, "Accessibility Service interrupted")
    }

    override fun onDestroy() {
        super.onDestroy()
        Log.d(TAG, "Accessibility Service destroyed")
        isMonitoring = false
    }
}
