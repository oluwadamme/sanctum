// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'usage_log.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UsageLog _$UsageLogFromJson(Map<String, dynamic> json) => UsageLog(
  date: DateTime.parse(json['date'] as String),
  bibleMinutes: (json['bibleMinutes'] as num?)?.toInt() ?? 0,
  prayerMinutes: (json['prayerMinutes'] as num?)?.toInt() ?? 0,
  focusMinutes: (json['focusMinutes'] as num?)?.toInt() ?? 0,
  appUsage:
      (json['appUsage'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, (e as num).toInt()),
      ) ??
      const {},
);

Map<String, dynamic> _$UsageLogToJson(UsageLog instance) => <String, dynamic>{
  'date': instance.date.toIso8601String(),
  'bibleMinutes': instance.bibleMinutes,
  'prayerMinutes': instance.prayerMinutes,
  'focusMinutes': instance.focusMinutes,
  'appUsage': instance.appUsage,
};
