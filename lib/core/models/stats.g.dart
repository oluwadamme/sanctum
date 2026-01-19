// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stats.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Stats _$StatsFromJson(Map<String, dynamic> json) => Stats(
  currentStreak: (json['currentStreak'] as num).toInt(),
  longestStreak: (json['longestStreak'] as num).toInt(),
  totalBibleMinutes: (json['totalBibleMinutes'] as num).toInt(),
  totalPrayerMinutes: (json['totalPrayerMinutes'] as num).toInt(),
  totalSessionsCompleted: (json['totalSessionsCompleted'] as num).toInt(),
  todayStats: UsageLog.fromJson(json['todayStats'] as Map<String, dynamic>),
  lastSessionDate: json['lastSessionDate'] == null
      ? null
      : DateTime.parse(json['lastSessionDate'] as String),
);

Map<String, dynamic> _$StatsToJson(Stats instance) => <String, dynamic>{
  'currentStreak': instance.currentStreak,
  'longestStreak': instance.longestStreak,
  'totalBibleMinutes': instance.totalBibleMinutes,
  'totalPrayerMinutes': instance.totalPrayerMinutes,
  'totalSessionsCompleted': instance.totalSessionsCompleted,
  'lastSessionDate': instance.lastSessionDate?.toIso8601String(),
  'todayStats': instance.todayStats,
};
