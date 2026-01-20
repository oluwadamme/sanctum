import 'package:json_annotation/json_annotation.dart';

part 'prayer_models.g.dart';

@JsonSerializable()
class PrayerEntry {
  final String id;
  final DateTime date;
  final String notes;
  final int durationSeconds;

  const PrayerEntry({
    required this.id,
    required this.date,
    required this.notes,
    required this.durationSeconds,
  });

  factory PrayerEntry.fromJson(Map<String, dynamic> json) => _$PrayerEntryFromJson(json);
  Map<String, dynamic> toJson() => _$PrayerEntryToJson(this);

  PrayerEntry copyWith({
    String? id,
    DateTime? date,
    String? notes,
    int? durationSeconds,
  }) {
    return PrayerEntry(
      id: id ?? this.id,
      date: date ?? this.date,
      notes: notes ?? this.notes,
      durationSeconds: durationSeconds ?? this.durationSeconds,
    );
  }
}
