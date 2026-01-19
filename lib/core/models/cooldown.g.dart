// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cooldown.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Cooldown _$CooldownFromJson(Map<String, dynamic> json) => Cooldown(
  id: json['id'] as String,
  startTime: DateTime.parse(json['startTime'] as String),
  durationMinutes: (json['durationMinutes'] as num).toInt(),
  reason: json['reason'] as String,
  isActive: json['isActive'] as bool,
);

Map<String, dynamic> _$CooldownToJson(Cooldown instance) => <String, dynamic>{
  'id': instance.id,
  'startTime': instance.startTime.toIso8601String(),
  'durationMinutes': instance.durationMinutes,
  'reason': instance.reason,
  'isActive': instance.isActive,
};
