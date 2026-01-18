import 'package:flutter/services.dart';

/// Abstract interface for platform-specific app blocking.
abstract class AppBlockingService {
  /// Check if the service has required permissions.
  Future<bool> hasPermission();

  /// Request required permissions from the user.
  Future<bool> requestPermission();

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
  bool get isMonitoring;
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

/// Android implementation using UsageStatsManager.
class AndroidAppBlockingService implements AppBlockingService {
  static const _channel = MethodChannel('com.sanctum/app_blocking');
  bool _isMonitoring = false;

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
      final result = await _channel.invokeMethod<bool>('requestUsageStatsPermission');
      return result ?? false;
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
          .map((e) => AppInfo.fromMap(Map<String, dynamic>.from(e)))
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
      _isMonitoring = true;
    } on PlatformException {
      _isMonitoring = false;
    }
  }

  @override
  Future<void> stopMonitoring() async {
    try {
      await _channel.invokeMethod('stopMonitoring');
      _isMonitoring = false;
    } on PlatformException {
      // Handle platform exception
    }
  }

  @override
  bool get isMonitoring => _isMonitoring;
}

/// iOS implementation (limited functionality due to platform restrictions).
class IOSAppBlockingService implements AppBlockingService {
  static const _channel = MethodChannel('com.sanctum/app_blocking');
  bool _isMonitoring = false;

  @override
  Future<bool> hasPermission() async {
    // iOS requires Screen Time / Family Controls entitlements
    try {
      final result = await _channel.invokeMethod<bool>('hasScreenTimePermission');
      return result ?? false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<bool> requestPermission() async {
    try {
      final result = await _channel.invokeMethod<bool>('requestScreenTimePermission');
      return result ?? false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<List<AppInfo>> getInstalledApps() async {
    // iOS doesn't allow listing installed apps
    return [];
  }

  @override
  Future<void> blockApp(String packageName) async {
    // iOS uses Screen Time API - requires entitlements
    try {
      await _channel.invokeMethod('setAppLimit', {
        'bundleId': packageName,
        'limitMinutes': 0, // Block immediately
      });
    } on PlatformException {
      // Handle platform exception
    }
  }

  @override
  Future<void> unblockApp(String packageName) async {
    try {
      await _channel.invokeMethod('removeAppLimit', {'bundleId': packageName});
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
    // iOS Screen Time API - set downtime
    try {
      await _channel.invokeMethod('setDowntime', {
        'enabled': true,
        'allowedApps': allowedPackages,
      });
    } on PlatformException {
      // Handle platform exception
    }
  }

  @override
  Future<void> unblockAll() async {
    try {
      await _channel.invokeMethod('setDowntime', {'enabled': false});
    } on PlatformException {
      // Handle platform exception
    }
  }

  @override
  Future<void> startMonitoring() async {
    _isMonitoring = true;
    // iOS monitoring handled by DeviceActivity framework
  }

  @override
  Future<void> stopMonitoring() async {
    _isMonitoring = false;
  }

  @override
  bool get isMonitoring => _isMonitoring;
}
