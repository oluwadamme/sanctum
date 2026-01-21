import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import 'package:sanctum/core/services/hive_service.dart';
import 'package:sanctum/core/models/cooldown.dart';

/// State for the cooldown system.
class CooldownState {
  final Cooldown? activeCooldown;
  final bool isInCooldown;
  final int remainingSeconds;

  const CooldownState({
    this.activeCooldown,
    this.isInCooldown = false,
    this.remainingSeconds = 0,
  });

  CooldownState copyWith({
    Cooldown? activeCooldown,
    bool? isInCooldown,
    int? remainingSeconds,
  }) {
    return CooldownState(
      activeCooldown: activeCooldown ?? this.activeCooldown,
      isInCooldown: isInCooldown ?? this.isInCooldown,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
    );
  }
}

/// Notifier for managing cooldown state.
class CooldownNotifier extends StateNotifier<CooldownState> {
  final HiveService _storage;
  Timer? _timer;
  static const String _storageKey = 'active_cooldown';

  CooldownNotifier(this._storage) : super(const CooldownState()) {
    _loadFromStorage();
  }

  /// Load any active cooldown from storage.
  Future<void> _loadFromStorage() async {
    final cooldown = _storage.load<Cooldown>(
      _storageKey,
      Cooldown.fromJson,
    );

    if (cooldown != null && cooldown.isActive && !cooldown.hasExpired) {
      state = CooldownState(
        activeCooldown: cooldown,
        isInCooldown: true,
        remainingSeconds: cooldown.remainingSeconds,
      );
      _startCountdown();
    } else if (cooldown != null && cooldown.hasExpired) {
      // Clean up expired cooldown
      await _storage.delete(_storageKey);
    }
  }

  /// Start a new cooldown.
  Future<void> startCooldown({
    required CooldownReason reason,
    int? durationMinutes,
  }) async {
    final cooldown = Cooldown.start(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      durationMinutes: durationMinutes ?? AppConstants.defaultCooldownMinutes,
      reason: reason.description,
    );

    await _storage.save<Cooldown>(
      _storageKey,
      cooldown,
      (c) => c.toJson(),
    );

    state = CooldownState(
      activeCooldown: cooldown,
      isInCooldown: true,
      remainingSeconds: cooldown.remainingSeconds,
    );

    _startCountdown();
  }

  /// Start the countdown timer.
  void _startCountdown() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final cooldown = state.activeCooldown;
      if (cooldown == null) {
        _timer?.cancel();
        return;
      }

      if (cooldown.hasExpired) {
        _endCooldown();
      } else {
        state = state.copyWith(
          remainingSeconds: cooldown.remainingSeconds,
        );
      }
    });
  }

  /// End the current cooldown.
  Future<void> _endCooldown() async {
    _timer?.cancel();
    await _storage.delete(_storageKey);
    state = const CooldownState();
  }

  /// Check if user is currently in cooldown.
  bool get isInCooldown => state.isInCooldown;

  /// Get remaining time formatted.
  String get remainingFormatted {
    final seconds = state.remainingSeconds;
    final mins = seconds ~/ 60;
    final secs = seconds % 60;
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

/// Provider for cooldown state.
final cooldownProvider =
    StateNotifierProvider<CooldownNotifier, CooldownState>((ref) {
  final storage = ref.watch(hiveServiceProvider);
  return CooldownNotifier(storage);
});
