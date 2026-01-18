import 'package:json_annotation/json_annotation.dart';

part 'session.g.dart';

/// Type of discipline session.
enum SessionType {
  @JsonValue('bible')
  bible,
  @JsonValue('prayer')
  prayer,
}

/// A discipline session (Bible reading or prayer).
@JsonSerializable()
class Session {
  final String id;
  final SessionType type;
  final int durationSeconds;
  final bool completed;
  final DateTime timestamp;

  const Session({
    required this.id,
    required this.type,
    required this.durationSeconds,
    required this.completed,
    required this.timestamp,
  });

  /// Create a new session that starts now.
  factory Session.start({
    required String id,
    required SessionType type,
  }) {
    return Session(
      id: id,
      type: type,
      durationSeconds: 0,
      completed: false,
      timestamp: DateTime.now(),
    );
  }

  factory Session.fromJson(Map<String, dynamic> json) =>
      _$SessionFromJson(json);
  Map<String, dynamic> toJson() => _$SessionToJson(this);

  Session copyWith({
    String? id,
    SessionType? type,
    int? durationSeconds,
    bool? completed,
    DateTime? timestamp,
  }) {
    return Session(
      id: id ?? this.id,
      type: type ?? this.type,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      completed: completed ?? this.completed,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  /// Mark this session as completed.
  Session complete() {
    return copyWith(completed: true);
  }

  /// Update the duration of this session.
  Session updateDuration(int seconds) {
    return copyWith(durationSeconds: seconds);
  }
}
