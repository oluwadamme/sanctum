import 'package:flutter_riverpod/flutter_riverpod.dart';

/// State for the prayer feature.
class PrayerState {
  final bool isDailyGoalReached;
  final int minutesPrayedToday;
  final int dailyGoalMinutes;
  final bool isLoading;

  const PrayerState({
    this.isDailyGoalReached = false,
    this.minutesPrayedToday = 0,
    this.dailyGoalMinutes = 10,
    this.isLoading = false,
  });

  PrayerState copyWith({
    bool? isDailyGoalReached,
    int? minutesPrayedToday,
    int? dailyGoalMinutes,
    bool? isLoading,
  }) {
    return PrayerState(
      isDailyGoalReached: isDailyGoalReached ?? this.isDailyGoalReached,
      minutesPrayedToday: minutesPrayedToday ?? this.minutesPrayedToday,
      dailyGoalMinutes: dailyGoalMinutes ?? this.dailyGoalMinutes,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

/// Notifier for managing prayer state.
class PrayerNotifier extends StateNotifier<PrayerState> {
  PrayerNotifier() : super(const PrayerState());

  void updateMinutesPrayed(int minutes) {
    final total = state.minutesPrayedToday + minutes;
    state = state.copyWith(
      minutesPrayedToday: total,
      isDailyGoalReached: total >= state.dailyGoalMinutes,
    );
  }
}

/// Provider for prayer state.
final prayerProvider = StateNotifierProvider<PrayerNotifier, PrayerState>((ref) {
  return PrayerNotifier();
});
