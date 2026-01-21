/// Application constants for the Sanctum app.
class AppConstants {
  AppConstants._();

  // Default settings
  static const int defaultDailyBibleMinutes = 15;
  static const int defaultDailyPrayerMinutes = 10;
  static const int defaultScreenTimeLimitMinutes = 120;
  static const int defaultCooldownMinutes = 30;
  static const bool defaultReminderEnabled = false;
  static const String defaultReminderTime = '07:00';

  // Session requirements
  static const int minimumSessionDurationSeconds = 60;
  static const int foregroundCheckIntervalMs = 1000;

  // Storage keys
  static const String userSettingsKey = 'user_settings';
  static const String currentUserKey = 'current_user';
  static const String sessionsKey = 'sessions';
  static const String rulesKey = 'rules';
  static const String statsKey = 'stats';
  static const String usageLogsKey = 'usage_logs';

  // Bible translations
  static const List<String> availableTranslations = [
    'nkjv',
    'nlt',
    'esv',
    'niv',
  ];
  static const String defaultTranslation = 'nkjv';
}
