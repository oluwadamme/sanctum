import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/app_blocking_service.dart';

/// State for app blocking.
class AppBlockingState {
  final bool hasPermission;
  final bool isMonitoring;
  final List<String> blockedApps;
  final List<AppInfo> installedApps;
  final bool isLoading;

  const AppBlockingState({
    this.hasPermission = false,
    this.isMonitoring = false,
    this.blockedApps = const [],
    this.installedApps = const [],
    this.isLoading = false,
  });

  AppBlockingState copyWith({
    bool? hasPermission,
    bool? isMonitoring,
    List<String>? blockedApps,
    List<AppInfo>? installedApps,
    bool? isLoading,
  }) {
    return AppBlockingState(
      hasPermission: hasPermission ?? this.hasPermission,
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

    final hasPermission = await _service.hasPermission();
    final blockedApps = await _service.getBlockedApps();
    final installedApps = await _service.getInstalledApps();

    state = state.copyWith(
      hasPermission: hasPermission,
      blockedApps: blockedApps,
      installedApps: installedApps,
      isMonitoring: _service.isMonitoring,
      isLoading: false,
    );
  }

  /// Request permission from the user.
  Future<bool> requestPermission() async {
    final granted = await _service.requestPermission();
    state = state.copyWith(hasPermission: granted);
    return granted;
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
      'com.sanctum', // Our app
      'com.android.dialer', // Phone
      'com.apple.mobilephone',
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
