import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sanctum/core/models/prayer_models.dart';
import 'package:sanctum/core/services/hive_service.dart';

/// State for the prayer feature.
class PrayerState {
  final bool isDailyGoalReached;
  final int minutesPrayedToday;
  final int dailyGoalMinutes;
  final String sessionNotes;
  final List<PrayerEntry> entries;
  final bool isLoading;

  const PrayerState({
    this.isDailyGoalReached = false,
    this.minutesPrayedToday = 0,
    this.dailyGoalMinutes = 10,
    this.sessionNotes = '',
    this.entries = const [],
    this.isLoading = false,
  });

  PrayerState copyWith({
    bool? isDailyGoalReached,
    int? minutesPrayedToday,
    int? dailyGoalMinutes,
    String? sessionNotes,
    List<PrayerEntry>? entries,
    bool? isLoading,
  }) {
    return PrayerState(
      isDailyGoalReached: isDailyGoalReached ?? this.isDailyGoalReached,
      minutesPrayedToday: minutesPrayedToday ?? this.minutesPrayedToday,
      dailyGoalMinutes: dailyGoalMinutes ?? this.dailyGoalMinutes,
      sessionNotes: sessionNotes ?? this.sessionNotes,
      entries: entries ?? this.entries,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

/// Notifier for managing prayer state.
class PrayerNotifier extends StateNotifier<PrayerState> {
  final HiveService _storage;

  PrayerNotifier(this._storage) : super(const PrayerState()) {
    _loadState();
  }

  void _loadState() {
    final entries = _storage.loadList<PrayerEntry>('prayer_entries', (json) => PrayerEntry.fromJson(json));

    final minutes = _storage.load<int>('prayer_minutes_today', (json) => json['value'] as int);

    state = state.copyWith(
      entries: entries,
      minutesPrayedToday: minutes ?? 0,
      isDailyGoalReached: (minutes ?? 0) >= state.dailyGoalMinutes,
    );
  }

  Future<void> updateMinutesPrayed(int minutes) async {
    final total = state.minutesPrayedToday + minutes;
    state = state.copyWith(
      minutesPrayedToday: total,
      isDailyGoalReached: total >= state.dailyGoalMinutes,
    );
    await _storage.save('prayer_minutes_today', total, (val) => {'value': val});
  }

  void updateSessionNotes(String notes) {
    state = state.copyWith(sessionNotes: notes);
  }

  Future<void> saveCurrentEntry(int durationSeconds) async {
    if (state.sessionNotes.trim().isEmpty && durationSeconds < 30) return;

    final entry = PrayerEntry(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      date: DateTime.now(),
      notes: state.sessionNotes,
      durationSeconds: durationSeconds,
    );

    final updatedEntries = [entry, ...state.entries];
    state = state.copyWith(entries: updatedEntries, sessionNotes: '');

    await _storage.saveList('prayer_entries', state.entries, (e) => e.toJson());
  }

  Future<void> updateEntry(PrayerEntry entry) async {
    final updatedEntries = state.entries.map((e) => e.id == entry.id ? entry : e).toList();
    state = state.copyWith(entries: updatedEntries);
    await _storage.saveList('prayer_entries', state.entries, (e) => e.toJson());
  }

  void clearNotes() {
    state = state.copyWith(sessionNotes: '');
  }
}

/// Provider for prayer state.
final prayerProvider = StateNotifierProvider<PrayerNotifier, PrayerState>((ref) {
  final storage = ref.watch(hiveServiceProvider);
  return PrayerNotifier(storage);
});
