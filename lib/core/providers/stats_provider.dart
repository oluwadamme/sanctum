import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sanctum/core/models/stats.dart';
import 'package:sanctum/core/services/hive_service.dart';

/// Notifier for managing user statistics.
class StatsNotifier extends StateNotifier<Stats> {
  final HiveService _storage;

  StatsNotifier(this._storage) : super(Stats.empty()) {
    _loadStats();
  }

  void _loadStats() {
    final stats = _storage.load<Stats>(
      'stats',
      (json) => Stats.fromJson(json),
    );
    if (stats != null) {
      state = stats;
    }
  }

  /// Update today's statistics.
  Future<void> updateTodayStats({
    int? bibleMinutes,
    int? prayerMinutes,
    int? focusMinutes,
  }) async {
    
    final newTodayStats = state.todayStats.copyWith(
      bibleMinutes: bibleMinutes != null ? state.todayStats.bibleMinutes + bibleMinutes : state.todayStats.bibleMinutes,
      prayerMinutes: prayerMinutes != null ? state.todayStats.prayerMinutes + prayerMinutes : state.todayStats.prayerMinutes,
      focusMinutes: focusMinutes != null ? state.todayStats.focusMinutes + focusMinutes : state.todayStats.focusMinutes,
    );
    
    final newState = state.copyWith(
      todayStats: newTodayStats,
    );
    
    state = newState;
    await _storage.save('stats', state, (s) => s.toJson());
  }
}

/// Provider for stats state.
final statsProvider = StateNotifierProvider<StatsNotifier, Stats>((ref) {
  final storage = ref.watch(hiveServiceProvider);
  return StatsNotifier(storage);
});
