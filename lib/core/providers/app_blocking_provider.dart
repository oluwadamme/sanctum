import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:sanctum/core/services/app_blocking_service.dart';

/// State for app blocking.
class AppBlockingState {
  final bool hasUsageStatsPermission;
  final bool hasAccessibilityPermission;
  final bool hasNotificationPolicyPermission;
  final bool isMonitoring;
  final List<String> blockedApps;
  final List<AppInfo> installedApps;
  final bool isLoading;

  const AppBlockingState({
    this.hasUsageStatsPermission = false,
    this.hasAccessibilityPermission = false,
    this.hasNotificationPolicyPermission = false,
    this.isMonitoring = false,
    this.blockedApps = const [],
    this.installedApps = const [],
    this.isLoading = false,
  });

  bool get hasAllPermissions =>
      hasUsageStatsPermission && hasAccessibilityPermission && hasNotificationPolicyPermission;

  AppBlockingState copyWith({
    bool? hasUsageStatsPermission,
    bool? hasAccessibilityPermission,
    bool? hasNotificationPolicyPermission,
    bool? isMonitoring,
    List<String>? blockedApps,
    List<AppInfo>? installedApps,
    bool? isLoading,
  }) {
    return AppBlockingState(
      hasUsageStatsPermission: hasUsageStatsPermission ?? this.hasUsageStatsPermission,
      hasAccessibilityPermission: hasAccessibilityPermission ?? this.hasAccessibilityPermission,
      hasNotificationPolicyPermission: hasNotificationPolicyPermission ?? this.hasNotificationPolicyPermission,
      isMonitoring: isMonitoring ?? this.isMonitoring,
      blockedApps: blockedApps ?? this.blockedApps,
      installedApps: installedApps ?? this.installedApps,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

/// Notifier for managing app blocking state.
class AppBlockingNotifier extends StateNotifier<AppBlockingState> {
  final AppBlockingService _service;

  AppBlockingNotifier(this._service) : super(const AppBlockingState()) {
    _initialize();
  }

  Future<void> _initialize() async {
    state = state.copyWith(isLoading: true);

    final hasUsageStats = await _service.hasPermission();
    final hasAccessibility = await _service.hasAccessibilityPermission();
    final hasNotificationPolicy = await _service.hasNotificationPolicyPermission();
    final blockedApps = await _service.getBlockedApps();
    final installedApps = await _service.getInstalledApps();
    final isMonitoring = await _service.isMonitoring();

    state = state.copyWith(
      hasUsageStatsPermission: hasUsageStats,
      hasAccessibilityPermission: hasAccessibility,
      hasNotificationPolicyPermission: hasNotificationPolicy,
      blockedApps: blockedApps,
      installedApps: installedApps,
      isMonitoring: isMonitoring,
      isLoading: false,
    );
  }

  /// Refresh permission status.
  Future<void> refreshPermissions() async {
    final hasUsageStats = await _service.hasPermission();
    final hasAccessibility = await _service.hasAccessibilityPermission();
    final hasNotificationPolicy = await _service.hasNotificationPolicyPermission();
    state = state.copyWith(
      hasUsageStatsPermission: hasUsageStats,
      hasAccessibilityPermission: hasAccessibility,
      hasNotificationPolicyPermission: hasNotificationPolicy,
    );
  }

  /// Request usage stats permission.
  Future<bool> requestUsageStatsPermission() async {
    await _service.requestPermission();
    // User needs to manually enable, so we just return true to indicate request was made
    return true;
  }

  /// Request accessibility permission.
  Future<bool> requestAccessibilityPermission() async {
    await _service.requestAccessibilityPermission();
    return true;
  }

  /// Request notification policy permission.
  Future<bool> requestNotificationPolicyPermission() async {
    await _service.requestNotificationPolicyPermission();
    return true;
  }

  /// Enable/disable DND.
  Future<void> setDoNotDisturb(bool enabled) async {
    await _service.setDoNotDisturb(enabled);
  }

  /// Block a specific app.
  Future<void> blockApp(String packageName) async {
    await _service.blockApp(packageName);
    state = state.copyWith(
      blockedApps: [...state.blockedApps, packageName],
    );
  }

  /// Unblock a specific app.
  Future<void> unblockApp(String packageName) async {
    await _service.unblockApp(packageName);
    state = state.copyWith(
      blockedApps: state.blockedApps.where((p) => p != packageName).toList(),
    );
  }

  /// Block all non-essential apps.
  Future<void> blockAllApps() async {
    const allowedApps = [
      'com.example.sanctum', // Our app
      'com.android.dialer', // Phone
      'com.google.android.dialer',
      'com.samsung.android.dialer',
      'com.android.emergency', // Emergency
    ];
    await _service.blockAllExcept(allowedApps);
    await _refresh();
  }

  /// Unblock all apps.
  Future<void> unblockAllApps() async {
    await _service.unblockAll();
    state = state.copyWith(blockedApps: []);
  }

  /// Start monitoring app launches.
  Future<void> startMonitoring() async {
    await _service.startMonitoring();
    state = state.copyWith(isMonitoring: true);
  }

  /// Stop monitoring app launches.
  Future<void> stopMonitoring() async {
    await _service.stopMonitoring();
    state = state.copyWith(isMonitoring: false);
  }

  Future<void> _refresh() async {
    final blockedApps = await _service.getBlockedApps();
    state = state.copyWith(blockedApps: blockedApps);
  }
}

/// Provider for platform-specific app blocking service.
final appBlockingServiceProvider = Provider<AppBlockingService>((ref) {
  if (Platform.isAndroid) {
    return AndroidAppBlockingService();
  } else if (Platform.isIOS) {
    return IOSAppBlockingService();
  }
  throw UnsupportedError('Platform not supported');
});

/// Provider for app blocking state.
final appBlockingProvider =
    StateNotifierProvider<AppBlockingNotifier, AppBlockingState>((ref) {
  final service = ref.watch(appBlockingServiceProvider);
  return AppBlockingNotifier(service);
});
