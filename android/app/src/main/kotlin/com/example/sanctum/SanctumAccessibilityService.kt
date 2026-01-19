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
        
        val eventType = event.eventType
        val packageName = event.packageName?.toString() ?: return

        // Skip our own app
        if (packageName == applicationContext.packageName) return

        if (eventType == AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED || 
            eventType == AccessibilityEvent.TYPE_WINDOW_CONTENT_CHANGED) {
            
            // 1. Block known blocked apps
            if (blockedPackages.contains(packageName)) {
                Log.d(TAG, "Blocked app detected: $packageName")
                onBlockedAppDetected?.invoke(packageName)
                bringAppToForeground()
                return
            }

            // 2. Block Recent Apps / Notification Shade (System UI)
            if (packageName == "com.android.systemui") {
                // We can't easily distinguish between notification shade and recent apps here
                // without looking at the window content, but if we are in strict focus mode,
                // we might want to just force back if they try to switch out.
                // However, some system dialogs are also in systemui.
                // A better approach is to check if the user is trying to leave Sanctum.
                // For now, let's just log and consider if we should force back.
                // bringAppToForeground() 
            }

            // 3. Anti-Bypass: Block access to Accessibility Settings if focus is active
            if (packageName == "com.android.settings") {
                val className = event.className?.toString() ?: ""
                if (className.contains("Accessibility", ignoreCase = true)) {
                    Log.d(TAG, "Anti-bypass: User trying to access Accessibility Settings")
                    // Perform GLOBAL_ACTION_HOME or GLOBAL_ACTION_BACK to prevent access
                    performGlobalAction(GLOBAL_ACTION_BACK)
                    bringAppToForeground()
                }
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
