import 'package:json_annotation/json_annotation.dart';

part 'usage_log.g.dart';

@JsonSerializable()
class UsageLog {
  final DateTime date;
  final int bibleMinutes;
  final int prayerMinutes;
  final int focusMinutes;
  final Map<String, int> appUsage; // packageName -> minutes

  const UsageLog({
    required this.date,
    this.bibleMinutes = 0,
    this.prayerMinutes = 0,
    this.focusMinutes = 0,
    this.appUsage = const {},
  });

  factory UsageLog.fromJson(Map<String, dynamic> json) => _$UsageLogFromJson(json);
  Map<String, dynamic> toJson() => _$UsageLogToJson(this);

  UsageLog copyWith({
    DateTime? date,
    int? bibleMinutes,
    int? prayerMinutes,
    int? focusMinutes,
    Map<String, int>? appUsage,
  }) {
    return UsageLog(
      date: date ?? this.date,
      bibleMinutes: bibleMinutes ?? this.bibleMinutes,
      prayerMinutes: prayerMinutes ?? this.prayerMinutes,
      focusMinutes: focusMinutes ?? this.focusMinutes,
      appUsage: appUsage ?? this.appUsage,
    );
  }
}
