// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_settings.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserSettings _$UserSettingsFromJson(Map<String, dynamic> json) => UserSettings(
  strictModeEnabled: json['strictModeEnabled'] as bool?,
  dailyBibleMinutes: (json['dailyBibleMinutes'] as num?)?.toInt(),
  dailyPrayerMinutes: (json['dailyPrayerMinutes'] as num?)?.toInt(),
  screenTimeLimitMinutes: (json['screenTimeLimitMinutes'] as num?)?.toInt(),
  cooldownMinutes: (json['cooldownMinutes'] as num?)?.toInt(),
  cooldownEnabled: json['cooldownEnabled'] as bool?,
  preferredTranslation: json['preferredTranslation'] as String?,
);

Map<String, dynamic> _$UserSettingsToJson(UserSettings instance) =>
    <String, dynamic>{
      'strictModeEnabled': instance.strictModeEnabled,
      'dailyBibleMinutes': instance.dailyBibleMinutes,
      'dailyPrayerMinutes': instance.dailyPrayerMinutes,
      'screenTimeLimitMinutes': instance.screenTimeLimitMinutes,
      'cooldownMinutes': instance.cooldownMinutes,
      'cooldownEnabled': instance.cooldownEnabled,
      'preferredTranslation': instance.preferredTranslation,
    };
