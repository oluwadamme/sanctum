import 'package:json_annotation/json_annotation.dart';
import 'package:sanctum/core/models/usage_log.dart';

part 'stats.g.dart';

/// User statistics for gamification (non-dopamine based).
@JsonSerializable()
class Stats {
  final int currentStreak;
  final int longestStreak;
  final int totalBibleMinutes;
  final int totalPrayerMinutes;
  final int totalSessionsCompleted;
  final DateTime? lastSessionDate;

  final UsageLog todayStats;

  const Stats({
    required this.currentStreak,
    required this.longestStreak,
    required this.totalBibleMinutes,
    required this.totalPrayerMinutes,
    required this.totalSessionsCompleted,
    required this.todayStats,
    this.lastSessionDate,
  });

  /// Default empty stats.
  factory Stats.empty() {
    return Stats(
      currentStreak: 0,
      longestStreak: 0,
      totalBibleMinutes: 0,
      totalPrayerMinutes: 0,
      totalSessionsCompleted: 0,
      todayStats: UsageLog(date: DateTime.now()),
    );
  }

  factory Stats.fromJson(Map<String, dynamic> json) => _$StatsFromJson(json);
  Map<String, dynamic> toJson() => _$StatsToJson(this);

  Stats copyWith({
    int? currentStreak,
    int? longestStreak,
    int? totalBibleMinutes,
    int? totalPrayerMinutes,
    int? totalSessionsCompleted,
    UsageLog? todayStats,
    DateTime? lastSessionDate,
  }) {
    return Stats(
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      totalBibleMinutes: totalBibleMinutes ?? this.totalBibleMinutes,
      totalPrayerMinutes: totalPrayerMinutes ?? this.totalPrayerMinutes,
      totalSessionsCompleted:
          totalSessionsCompleted ?? this.totalSessionsCompleted,
      todayStats: todayStats ?? this.todayStats,
      lastSessionDate: lastSessionDate ?? this.lastSessionDate,
    );
  }

  /// Record a completed session and update stats.
  Stats recordSession({
    required bool isBible,
    required int minutes,
  }) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final lastDate = lastSessionDate != null
        ? DateTime(
            lastSessionDate!.year, lastSessionDate!.month, lastSessionDate!.day)
        : null;

    int newStreak = currentStreak;
    if (lastDate == null || lastDate.isBefore(today.subtract(const Duration(days: 1)))) {
      // Streak broken or first session
      newStreak = 1;
    } else if (lastDate.isBefore(today)) {
      // Consecutive day
      newStreak = currentStreak + 1;
    }
    // If same day, streak stays the same

    final newTodayStats = todayStats.copyWith(
      bibleMinutes: isBible ? todayStats.bibleMinutes + minutes : todayStats.bibleMinutes,
      prayerMinutes: !isBible ? todayStats.prayerMinutes + minutes : todayStats.prayerMinutes,
    );

    return Stats(
      currentStreak: newStreak,
      longestStreak: newStreak > longestStreak ? newStreak : longestStreak,
      totalBibleMinutes:
          isBible ? totalBibleMinutes + minutes : totalBibleMinutes,
      totalPrayerMinutes:
          isBible ? totalPrayerMinutes : totalPrayerMinutes + minutes,
      totalSessionsCompleted: totalSessionsCompleted + 1,
      todayStats: newTodayStats,
      lastSessionDate: now,
    );
  }
}
