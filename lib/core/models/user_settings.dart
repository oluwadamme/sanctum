import 'package:json_annotation/json_annotation.dart';

import '../../../core/constants/app_constants.dart';

part 'user_settings.g.dart';

/// User settings for discipline configuration.
@JsonSerializable()
class UserSettings {
  final bool strictModeEnabled;
  final int dailyBibleMinutes;
  final int dailyPrayerMinutes;
  final int screenTimeLimitMinutes;
  final int cooldownMinutes;
  final bool cooldownEnabled;
  final String preferredTranslation;

  const UserSettings({
    required this.strictModeEnabled,
    required this.dailyBibleMinutes,
    required this.dailyPrayerMinutes,
    required this.screenTimeLimitMinutes,
    required this.cooldownMinutes,
    required this.cooldownEnabled,
    required this.preferredTranslation,
  });

  /// Default settings for new users.
  factory UserSettings.defaults() {
    return UserSettings(
      strictModeEnabled: false,
      dailyBibleMinutes: AppConstants.defaultDailyBibleMinutes,
      dailyPrayerMinutes: AppConstants.defaultDailyPrayerMinutes,
      screenTimeLimitMinutes: AppConstants.defaultScreenTimeLimitMinutes,
      cooldownMinutes: AppConstants.defaultCooldownMinutes,
      cooldownEnabled: true,
      preferredTranslation: AppConstants.defaultTranslation,
    );
  }

  factory UserSettings.fromJson(Map<String, dynamic> json) =>
      _$UserSettingsFromJson(json);
  Map<String, dynamic> toJson() => _$UserSettingsToJson(this);

  UserSettings copyWith({
    bool? strictModeEnabled,
    int? dailyBibleMinutes,
    int? dailyPrayerMinutes,
    int? screenTimeLimitMinutes,
    int? cooldownMinutes,
    bool? cooldownEnabled,
    String? preferredTranslation,
  }) {
    return UserSettings(
      strictModeEnabled: strictModeEnabled ?? this.strictModeEnabled,
      dailyBibleMinutes: dailyBibleMinutes ?? this.dailyBibleMinutes,
      dailyPrayerMinutes: dailyPrayerMinutes ?? this.dailyPrayerMinutes,
      screenTimeLimitMinutes:
          screenTimeLimitMinutes ?? this.screenTimeLimitMinutes,
      cooldownMinutes: cooldownMinutes ?? this.cooldownMinutes,
      cooldownEnabled: cooldownEnabled ?? this.cooldownEnabled,
      preferredTranslation: preferredTranslation ?? this.preferredTranslation,
    );
  }
}
