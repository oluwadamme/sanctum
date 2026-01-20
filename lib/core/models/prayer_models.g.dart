// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'prayer_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PrayerEntry _$PrayerEntryFromJson(Map<String, dynamic> json) => PrayerEntry(
  id: json['id'] as String,
  date: DateTime.parse(json['date'] as String),
  notes: json['notes'] as String,
  durationSeconds: (json['durationSeconds'] as num).toInt(),
);

Map<String, dynamic> _$PrayerEntryToJson(PrayerEntry instance) =>
    <String, dynamic>{
      'id': instance.id,
      'date': instance.date.toIso8601String(),
      'notes': instance.notes,
      'durationSeconds': instance.durationSeconds,
    };
