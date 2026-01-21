package com.example.sanctum

import android.app.AppOpsManager
import android.app.usage.UsageStats
import android.app.usage.UsageStatsManager
import android.content.Context
import android.content.Intent
import android.content.pm.ApplicationInfo
import android.content.pm.PackageManager
import android.os.Build
import android.os.Process
import android.provider.Settings
import android.text.TextUtils
import android.util.Base64
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.drawable.BitmapDrawable
import android.graphics.drawable.Drawable
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.util.Calendar

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.sanctum/app_blocking"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            android.util.Log.d("SanctumChannel", "Method called: ${call.method}")
            when (call.method) {
                // Permission checks
                "hasUsageStatsPermission" -> {
                    result.success(hasUsageStatsPermission())
                }
                "requestUsageStatsPermission" -> {
                    requestUsageStatsPermission()
                    result.success(true)
                }
                "hasAccessibilityPermission" -> {
                    result.success(isAccessibilityServiceEnabled())
                }
                "requestAccessibilityPermission" -> {
                    requestAccessibilityPermission()
                    result.success(true)
                }

                // App listing
                "getInstalledApps" -> {
                    val apps = getInstalledApps()
                    result.success(apps)
                }

                // Blocking control
                "blockApp" -> {
                    val packageName = call.argument<String>("packageName")
                    if (packageName != null) {
                        SanctumAccessibilityService.blockedPackages.add(packageName)
                        result.success(true)
                    } else {
                        result.error("INVALID_ARGUMENT", "packageName is required", null)
                    }
                }
                "unblockApp" -> {
                    val packageName = call.argument<String>("packageName")
                    if (packageName != null) {
                        SanctumAccessibilityService.blockedPackages.remove(packageName)
                        result.success(true)
                    } else {
                        result.error("INVALID_ARGUMENT", "packageName is required", null)
                    }
                }
                "getBlockedApps" -> {
                    result.success(SanctumAccessibilityService.blockedPackages.toList())
                }
                "blockAllExcept" -> {
                    val allowedPackages = call.argument<List<String>>("allowedPackages") ?: emptyList()
                    blockAllExcept(allowedPackages)
                    result.success(true)
                }
                "unblockAll" -> {
                    SanctumAccessibilityService.blockedPackages.clear()
                    result.success(true)
                }

                // Monitoring control
                "startMonitoring" -> {
                    SanctumAccessibilityService.isMonitoring = true
                    result.success(true)
                }
                "stopMonitoring" -> {
                    SanctumAccessibilityService.isMonitoring = false
                    result.success(true)
                }
                "isMonitoring" -> {
                    result.success(SanctumAccessibilityService.isMonitoring)
                }

                // DND / Notification Control
                "hasNotificationPolicyPermission" -> {
                    result.success(hasNotificationPolicyPermission())
                }
                "requestNotificationPolicyPermission" -> {
                    requestNotificationPolicyPermission()
                    result.success(true)
                }
                "setDoNotDisturb" -> {
                    val enabled = call.argument<Boolean>("enabled") ?: false
                    setDoNotDisturb(enabled)
                    result.success(true)
                }

                // Usage stats
                "getUsageStats" -> {
                    val days = call.argument<Int>("days") ?: 1
                    val stats = getUsageStats(days)
                    result.success(stats)
                }

                else -> {
                    result.notImplemented()
                }
            }
        }

        // Set up callback for blocked app detection
        SanctumAccessibilityService.onBlockedAppDetected = { packageName ->
            flutterEngine.dartExecutor.binaryMessenger.let { messenger ->
                MethodChannel(messenger, CHANNEL).invokeMethod("onBlockedAppDetected", packageName)
            }
        }
    }

    private fun hasUsageStatsPermission(): Boolean {
        val appOps = getSystemService(Context.APP_OPS_SERVICE) as AppOpsManager
        val mode = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            appOps.unsafeCheckOpNoThrow(
                AppOpsManager.OPSTR_GET_USAGE_STATS,
                Process.myUid(),
                packageName
            )
        } else {
            @Suppress("DEPRECATION")
            appOps.checkOpNoThrow(
                AppOpsManager.OPSTR_GET_USAGE_STATS,
                Process.myUid(),
                packageName
            )
        }
        return mode == AppOpsManager.MODE_ALLOWED
    }

    private fun requestUsageStatsPermission() {
        val intent = Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS)
        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        startActivity(intent)
    }

    private fun isAccessibilityServiceEnabled(): Boolean {
        val expectedServiceName = "$packageName/${SanctumAccessibilityService::class.java.canonicalName}"
        val enabledServices = Settings.Secure.getString(
            contentResolver,
            Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES
        ) ?: return false
        
        return enabledServices.split(':').any { service ->
            service.equals(expectedServiceName, ignoreCase = true)
        }
    }

    private fun requestAccessibilityPermission() {
        val intent = Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS)
        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        startActivity(intent)
    }

    private fun hasNotificationPolicyPermission(): Boolean {
        val notificationManager = getSystemService(Context.NOTIFICATION_SERVICE) as android.app.NotificationManager
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            notificationManager.isNotificationPolicyAccessGranted
        } else {
            true
        }
    }

    private fun requestNotificationPolicyPermission() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            val intent = Intent(Settings.ACTION_NOTIFICATION_POLICY_ACCESS_SETTINGS)
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            startActivity(intent)
        }
    }

    private fun setDoNotDisturb(enabled: Boolean) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            val notificationManager = getSystemService(Context.NOTIFICATION_SERVICE) as android.app.NotificationManager
            if (notificationManager.isNotificationPolicyAccessGranted) {
                val filter = if (enabled) {
                    android.app.NotificationManager.INTERRUPTION_FILTER_NONE
                } else {
                    android.app.NotificationManager.INTERRUPTION_FILTER_ALL
                }
                notificationManager.setInterruptionFilter(filter)
            }
        }
    }

    private fun getInstalledApps(): List<Map<String, Any?>> {
        val pm = packageManager
        val apps = mutableListOf<Map<String, Any?>>()
        
        val packages = pm.getInstalledApplications(PackageManager.GET_META_DATA)
        for (app in packages) {
            // Skip system apps that are typically not user-facing
            val isSystemApp = (app.flags and ApplicationInfo.FLAG_SYSTEM) != 0
            val isUpdatedSystem = (app.flags and ApplicationInfo.FLAG_UPDATED_SYSTEM_APP) != 0
            
            // Include if it's not a pure system app, or if it's been updated
            if (!isSystemApp || isUpdatedSystem) {
                val appName = pm.getApplicationLabel(app).toString()
                val iconBase64 = try {
                    val drawable = pm.getApplicationIcon(app)
                    drawableToBase64(drawable)
                } catch (e: Exception) {
                    null
                }
                
                apps.add(mapOf(
                    "packageName" to app.packageName,
                    "appName" to appName,
                    "iconBase64" to iconBase64,
                    "isSystemApp" to isSystemApp
                ))
            }
        }
        
        return apps.sortedBy { it["appName"] as String }
    }

    private fun drawableToBase64(drawable: Drawable): String? {
        val bitmap = when (drawable) {
            is BitmapDrawable -> drawable.bitmap
            else -> {
                val width = drawable.intrinsicWidth.coerceAtLeast(1)
                val height = drawable.intrinsicHeight.coerceAtLeast(1)
                val bmp = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
                val canvas = Canvas(bmp)
                drawable.setBounds(0, 0, canvas.width, canvas.height)
                drawable.draw(canvas)
                bmp
            }
        }
        
        val outputStream = ByteArrayOutputStream()
        bitmap.compress(Bitmap.CompressFormat.PNG, 50, outputStream)
        return Base64.encodeToString(outputStream.toByteArray(), Base64.NO_WRAP)
    }

    private fun blockAllExcept(allowedPackages: List<String>) {
        val pm = packageManager
        val packages = pm.getInstalledApplications(PackageManager.GET_META_DATA)
        
        SanctumAccessibilityService.blockedPackages.clear()
        
        for (app in packages) {
            // Don't block allowed packages
            if (allowedPackages.contains(app.packageName)) continue
            // Don't block our own app
            if (app.packageName == packageName) continue
            // Don't block essential system apps
            if (isEssentialSystemApp(app.packageName)) continue
            
            SanctumAccessibilityService.blockedPackages.add(app.packageName)
        }
    }

    private fun isEssentialSystemApp(packageName: String): Boolean {
        val essentialPackages = listOf(
            "com.android.systemui",
            "com.android.settings",
            "com.android.dialer",
            "com.android.phone",
            "com.android.emergency",
            "com.android.launcher",
            "com.google.android.dialer",
            "com.samsung.android.dialer",
            "com.samsung.android.incallui"
        )
        return essentialPackages.any { packageName.startsWith(it) }
    }

    private fun getUsageStats(days: Int): List<Map<String, Any>> {
        if (!hasUsageStatsPermission()) {
            return emptyList()
        }
        
        val usageStatsManager = getSystemService(Context.USAGE_STATS_SERVICE) as UsageStatsManager
        val calendar = Calendar.getInstance()
        val endTime = calendar.timeInMillis
        calendar.add(Calendar.DAY_OF_YEAR, -days)
        val startTime = calendar.timeInMillis
        
        val stats = usageStatsManager.queryUsageStats(
            UsageStatsManager.INTERVAL_DAILY,
            startTime,
            endTime
        )
        
        return stats
            .filter { it.totalTimeInForeground > 0 }
            .map { stat ->
                mapOf(
                    "packageName" to stat.packageName,
                    "totalTimeInForeground" to stat.totalTimeInForeground,
                    "lastTimeUsed" to stat.lastTimeUsed
                )
            }
    }
}
