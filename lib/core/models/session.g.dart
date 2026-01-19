// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Session _$SessionFromJson(Map<String, dynamic> json) => Session(
  id: json['id'] as String,
  type: $enumDecode(_$SessionTypeEnumMap, json['type']),
  durationSeconds: (json['durationSeconds'] as num).toInt(),
  completed: json['completed'] as bool,
  timestamp: DateTime.parse(json['timestamp'] as String),
);

Map<String, dynamic> _$SessionToJson(Session instance) => <String, dynamic>{
  'id': instance.id,
  'type': _$SessionTypeEnumMap[instance.type]!,
  'durationSeconds': instance.durationSeconds,
  'completed': instance.completed,
  'timestamp': instance.timestamp.toIso8601String(),
};

const _$SessionTypeEnumMap = {
  SessionType.bible: 'bible',
  SessionType.prayer: 'prayer',
};
