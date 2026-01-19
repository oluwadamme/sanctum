import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:sanctum/core/models/cooldown.dart';
import 'package:sanctum/core/providers/cooldown_provider.dart';
import 'package:sanctum/core/providers/app_blocking_provider.dart';

/// State for focus mode.
enum FocusSessionType { bible, prayer }

class FocusState {
  final bool isActive;
  final FocusSessionType? sessionType;
  final DateTime? startTime;
  final int elapsedSeconds;
  final int targetMinutes;
  final bool canComplete;

  const FocusState({
    this.isActive = false,
    this.sessionType,
    this.startTime,
    this.elapsedSeconds = 0,
    this.targetMinutes = 15,
    this.canComplete = false,
  });

  FocusState copyWith({
    bool? isActive,
    FocusSessionType? sessionType,
    DateTime? startTime,
    int? elapsedSeconds,
    int? targetMinutes,
    bool? canComplete,
  }) {
    return FocusState(
      isActive: isActive ?? this.isActive,
      sessionType: sessionType ?? this.sessionType,
      startTime: startTime ?? this.startTime,
      elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
      targetMinutes: targetMinutes ?? this.targetMinutes,
      canComplete: canComplete ?? this.canComplete,
    );
  }

  double get progress {
    final targetSeconds = targetMinutes * 60;
    return (elapsedSeconds / targetSeconds).clamp(0.0, 1.0);
  }
}

/// Notifier for managing focus mode.
class FocusNotifier extends StateNotifier<FocusState> {
  final Ref _ref;
  Timer? _timer;

  FocusNotifier(this._ref) : super(const FocusState());

  /// Start a focus session.
  Future<void> startSession({
    required FocusSessionType type,
    required int targetMinutes,
  }) async {
    // Block other apps
    final blocking = _ref.read(appBlockingProvider.notifier);
    await blocking.blockAllApps();

    state = FocusState(
      isActive: true,
      sessionType: type,
      startTime: DateTime.now(),
      elapsedSeconds: 0,
      targetMinutes: targetMinutes,
      canComplete: false,
    );

    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final newElapsed = state.elapsedSeconds + 1;
      final canComplete = newElapsed >= (state.targetMinutes * 60);

      state = state.copyWith(
        elapsedSeconds: newElapsed,
        canComplete: canComplete,
      );
    });
  }

  /// Complete the session successfully.
  Future<void> completeSession() async {
    if (!state.canComplete) return;

    _timer?.cancel();

    // Unblock apps
    final blocking = _ref.read(appBlockingProvider.notifier);
    await blocking.unblockAllApps();

    state = const FocusState();
  }

  /// Exit session early (triggers cooldown).
  Future<void> exitEarly() async {
    _timer?.cancel();

    // Trigger cooldown
    final cooldown = _ref.read(cooldownProvider.notifier);
    await cooldown.startCooldown(reason: CooldownReason.manualExit);

    // Unblock apps (but user is now in cooldown)
    final blocking = _ref.read(appBlockingProvider.notifier);
    await blocking.unblockAllApps();

    state = const FocusState();
  }

  /// Handle app going to background (potential bypass).
  Future<void> onAppBackgrounded() async {
    if (!state.isActive) return;

    // Grace period of 5 seconds before triggering cooldown
    await Future.delayed(const Duration(seconds: 5));

    // If still in background, trigger cooldown
    if (state.isActive) {
      await exitEarly();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

/// Provider for focus mode state.
final focusProvider =
    StateNotifierProvider<FocusNotifier, FocusState>((ref) {
  return FocusNotifier(ref);
});
