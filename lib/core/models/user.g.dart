// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

User _$UserFromJson(Map<String, dynamic> json) => User(
  id: json['id'] as String,
  isGuest: json['isGuest'] as bool,
  createdAt: DateTime.parse(json['createdAt'] as String),
  settings: UserSettings.fromJson(json['settings'] as Map<String, dynamic>),
);

Map<String, dynamic> _$UserToJson(User instance) => <String, dynamic>{
  'id': instance.id,
  'isGuest': instance.isGuest,
  'createdAt': instance.createdAt.toIso8601String(),
  'settings': instance.settings,
};
