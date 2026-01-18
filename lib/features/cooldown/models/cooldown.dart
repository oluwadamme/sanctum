import 'package:json_annotation/json_annotation.dart';

part 'cooldown.g.dart';

/// Cooldown state when user attempts to bypass discipline.
@JsonSerializable()
class Cooldown {
  final String id;
  final DateTime startTime;
  final int durationMinutes;
  final String reason;
  final bool isActive;

  const Cooldown({
    required this.id,
    required this.startTime,
    required this.durationMinutes,
    required this.reason,
    required this.isActive,
  });

  factory Cooldown.fromJson(Map<String, dynamic> json) =>
      _$CooldownFromJson(json);
  Map<String, dynamic> toJson() => _$CooldownToJson(this);

  /// Create a new cooldown starting now.
  factory Cooldown.start({
    required String id,
    required int durationMinutes,
    required String reason,
  }) {
    return Cooldown(
      id: id,
      startTime: DateTime.now(),
      durationMinutes: durationMinutes,
      reason: reason,
      isActive: true,
    );
  }

  /// Check if the cooldown has expired.
  bool get hasExpired {
    final endTime = startTime.add(Duration(minutes: durationMinutes));
    return DateTime.now().isAfter(endTime);
  }

  /// Get remaining time in seconds.
  int get remainingSeconds {
    if (!isActive || hasExpired) return 0;
    final endTime = startTime.add(Duration(minutes: durationMinutes));
    return endTime.difference(DateTime.now()).inSeconds;
  }

  /// Get remaining time formatted as MM:SS.
  String get remainingFormatted {
    final seconds = remainingSeconds;
    final mins = seconds ~/ 60;
    final secs = seconds % 60;
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  /// Mark cooldown as complete/cancelled.
  Cooldown complete() {
    return Cooldown(
      id: id,
      startTime: startTime,
      durationMinutes: durationMinutes,
      reason: reason,
      isActive: false,
    );
  }
}

/// Reasons for triggering a cooldown.
enum CooldownReason {
  bypassAttempt('Attempted to bypass discipline'),
  forceClose('Force closed during session'),
  disabledStrictMode('Disabled strict mode early'),
  manualExit('Exited session early');

  final String description;
  const CooldownReason(this.description);
}
