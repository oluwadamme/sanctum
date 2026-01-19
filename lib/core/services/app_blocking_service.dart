import 'package:flutter/services.dart';

/// Abstract interface for platform-specific app blocking.
abstract class AppBlockingService {
  /// Check if the service has required permissions.
  Future<bool> hasPermission();

  /// Request required permissions from the user.
  Future<bool> requestPermission();

  /// Check if accessibility service is enabled.
  Future<bool> hasAccessibilityPermission();

  /// Request accessibility service permission.
  Future<bool> requestAccessibilityPermission();

  /// Get list of installed apps.
  Future<List<AppInfo>> getInstalledApps();

  /// Block a specific app by package name.
  Future<void> blockApp(String packageName);

  /// Unblock a specific app.
  Future<void> unblockApp(String packageName);

  /// Get list of currently blocked apps.
  Future<List<String>> getBlockedApps();

  /// Check if an app is currently blocked.
  Future<bool> isAppBlocked(String packageName);

  /// Block all apps except allowed ones.
  Future<void> blockAllExcept(List<String> allowedPackages);

  /// Unblock all apps.
  Future<void> unblockAll();

  /// Start monitoring app launches.
  Future<void> startMonitoring();

  /// Stop monitoring app launches.
  Future<void> stopMonitoring();

  /// Check if currently monitoring.
  Future<bool> isMonitoring();

  /// Check if notification policy permission is granted (DND).
  Future<bool> hasNotificationPolicyPermission();

  /// Request notification policy permission.
  Future<bool> requestNotificationPolicyPermission();

  /// Enable or disable Do Not Disturb mode.
  Future<void> setDoNotDisturb(bool enabled);

  /// Get usage statistics for the past N days.
  Future<List<UsageStatInfo>> getUsageStats({int days = 1});
}

/// Information about an installed app.
class AppInfo {
  final String packageName;
  final String appName;
  final String? iconBase64;
  final bool isSystemApp;

  const AppInfo({
    required this.packageName,
    required this.appName,
    this.iconBase64,
    this.isSystemApp = false,
  });

  factory AppInfo.fromMap(Map<String, dynamic> map) {
    return AppInfo(
      packageName: map['packageName'] as String,
      appName: map['appName'] as String,
      iconBase64: map['iconBase64'] as String?,
      isSystemApp: map['isSystemApp'] as bool? ?? false,
    );
  }
}

/// Usage statistics for an app.
class UsageStatInfo {
  final String packageName;
  final int totalTimeInForegroundMs;
  final int lastTimeUsedMs;

  const UsageStatInfo({required this.packageName, required this.totalTimeInForegroundMs, required this.lastTimeUsedMs});

  factory UsageStatInfo.fromMap(Map<String, dynamic> map) {
    return UsageStatInfo(
      packageName: map['packageName'] as String,
      totalTimeInForegroundMs: map['totalTimeInForeground'] as int,
      lastTimeUsedMs: map['lastTimeUsed'] as int,
    );
  }

  Duration get totalTimeInForeground => Duration(milliseconds: totalTimeInForegroundMs);

  DateTime get lastTimeUsed => DateTime.fromMillisecondsSinceEpoch(lastTimeUsedMs);
}

/// Android implementation using UsageStatsManager and AccessibilityService.
class AndroidAppBlockingService implements AppBlockingService {
  static const _channel = MethodChannel('com.sanctum/app_blocking');

  /// Set up listener for blocked app detection events.
  static void setBlockedAppCallback(void Function(String packageName) callback) {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onBlockedAppDetected') {
        final packageName = call.arguments as String;
        callback(packageName);
      }
    });
  }

  @override
  Future<bool> hasPermission() async {
    try {
      final result = await _channel.invokeMethod<bool>('hasUsageStatsPermission');
      return result ?? false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<bool> requestPermission() async {
    try {
      await _channel.invokeMethod<bool>('requestUsageStatsPermission');
      return true;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<bool> hasAccessibilityPermission() async {
    try {
      final result = await _channel.invokeMethod<bool>('hasAccessibilityPermission');
      return result ?? false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<bool> requestAccessibilityPermission() async {
    try {
      await _channel.invokeMethod<bool>('requestAccessibilityPermission');
      return true;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<List<AppInfo>> getInstalledApps() async {
    try {
      final result = await _channel.invokeMethod<List>('getInstalledApps');
      if (result == null) return [];
      return result
          .map((e) => AppInfo.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList();
    } on PlatformException {
      return [];
    }
  }

  @override
  Future<void> blockApp(String packageName) async {
    try {
      await _channel.invokeMethod('blockApp', {'packageName': packageName});
    } on PlatformException {
      // Handle platform exception
    }
  }

  @override
  Future<void> unblockApp(String packageName) async {
    try {
      await _channel.invokeMethod('unblockApp', {'packageName': packageName});
    } on PlatformException {
      // Handle platform exception
    }
  }

  @override
  Future<List<String>> getBlockedApps() async {
    try {
      final result = await _channel.invokeMethod<List>('getBlockedApps');
      return result?.cast<String>() ?? [];
    } on PlatformException {
      return [];
    }
  }

  @override
  Future<bool> isAppBlocked(String packageName) async {
    final blocked = await getBlockedApps();
    return blocked.contains(packageName);
  }

  @override
  Future<void> blockAllExcept(List<String> allowedPackages) async {
    try {
      await _channel.invokeMethod('blockAllExcept', {
        'allowedPackages': allowedPackages,
      });
    } on PlatformException {
      // Handle platform exception
    }
  }

  @override
  Future<void> unblockAll() async {
    try {
      await _channel.invokeMethod('unblockAll');
    } on PlatformException {
      // Handle platform exception
    }
  }

  @override
  Future<void> startMonitoring() async {
    try {
      await _channel.invokeMethod('startMonitoring');
    } on PlatformException {
      // Handle platform exception
    }
  }

  @override
  Future<void> stopMonitoring() async {
    try {
      await _channel.invokeMethod('stopMonitoring');
    } on PlatformException {
      // Handle platform exception
    }
  }

  @override
  Future<bool> isMonitoring() async {
    try {
      final result = await _channel.invokeMethod<bool>('isMonitoring');
      return result ?? false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<bool> hasNotificationPolicyPermission() async {
    try {
      final result = await _channel.invokeMethod<bool>('hasNotificationPolicyPermission');
      return result ?? false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<bool> requestNotificationPolicyPermission() async {
    try {
      await _channel.invokeMethod('requestNotificationPolicyPermission');
      return true;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<void> setDoNotDisturb(bool enabled) async {
    try {
      await _channel.invokeMethod('setDoNotDisturb', {'enabled': enabled});
    } on PlatformException {
      // Handle
    }
  }

  @override
  Future<List<UsageStatInfo>> getUsageStats({int days = 1}) async {
    try {
      final result = await _channel.invokeMethod<List>('getUsageStats', {'days': days});
      if (result == null) return [];
      return result.map((e) => UsageStatInfo.fromMap(Map<String, dynamic>.from(e as Map))).toList();
    } on PlatformException {
      return [];
    }
  }
}

/// iOS implementation (limited functionality due to platform restrictions).
class IOSAppBlockingService implements AppBlockingService {
  static const _channel = MethodChannel('com.sanctum/app_blocking');

  @override
  Future<bool> hasPermission() async {
    // On iOS, 'hasPermission' typically refers to Screen Time authorization
    return hasAccessibilityPermission();
  }

  @override
  Future<bool> requestPermission() async {
    return requestAccessibilityPermission();
  }

  /// Open the native iOS FamilyActivityPicker.
  Future<void> openAppPicker() async {
    try {
      await _channel.invokeMethod('selectApps');
    } on PlatformException {
      // Handle
    }
  }

  @override
  Future<bool> hasAccessibilityPermission() async {
    try {
      final result = await _channel.invokeMethod<bool>('hasScreenTimePermission');
      return result ?? false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<bool> requestAccessibilityPermission() async {
    try {
      final result = await _channel.invokeMethod<bool>('requestScreenTimePermission');
      return result ?? false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<bool> hasNotificationPolicyPermission() async => true;

  @override
  Future<bool> requestNotificationPolicyPermission() async => true;

  @override
  Future<void> setDoNotDisturb(bool enabled) async {}

  @override
  Future<List<AppInfo>> getInstalledApps() async => [];

  @override
  Future<void> blockApp(String packageName) async {
    // Individual app blocking is handled via selection on iOS.
    // For specific integration, we could pass tokens if we had them.
  }

  @override
  Future<void> unblockApp(String packageName) async {}

  @override
  Future<List<String>> getBlockedApps() async => [];

  @override
  Future<bool> isAppBlocked(String packageName) async => false;

  @override
  Future<void> blockAllExcept(List<String> allowedPackages) async {
    try {
      await _channel.invokeMethod('blockAllApps');
    } on PlatformException {
      // Handle
    }
  }

  @override
  Future<void> unblockAll() async {
    try {
      await _channel.invokeMethod('unblockAll');
    } on PlatformException {
      // Handle
    }
  }

  @override
  Future<void> startMonitoring() async {
    try {
      await _channel.invokeMethod('setAppLimit', {'enabled': true});
    } on PlatformException {
      // Handle
    }
  }

  @override
  Future<void> stopMonitoring() async {
    try {
      await _channel.invokeMethod('setAppLimit', {'enabled': false});
    } on PlatformException {
      // Handle
    }
  }

  @override
  Future<bool> isMonitoring() async {
    try {
      final result = await _channel.invokeMethod<bool>('isMonitoring');
      return result ?? false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<List<UsageStatInfo>> getUsageStats({int days = 1}) async => [];
}
