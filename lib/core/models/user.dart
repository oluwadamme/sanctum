import 'package:json_annotation/json_annotation.dart';
import 'package:sanctum/core/models/user_settings.dart';

part 'user.g.dart';

/// User model for guest and authenticated users.
@JsonSerializable()
class User {
  final String id;
  final bool isGuest;
  final DateTime createdAt;

  final UserSettings settings;

  const User({
    required this.id,
    required this.isGuest,
    required this.createdAt,
    required this.settings,
  });

  /// Create a new guest user.
  factory User.guest() {
    return User(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      isGuest: true,
      createdAt: DateTime.now(),
      settings: UserSettings.defaults(),
    );
  }

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);
  Map<String, dynamic> toJson() => _$UserToJson(this);

  User copyWith({
    String? id,
    bool? isGuest,
    DateTime? createdAt,
    UserSettings? settings,
  }) {
    return User(
      id: id ?? this.id,
      isGuest: isGuest ?? this.isGuest,
      createdAt: createdAt ?? this.createdAt,
      settings: settings ?? this.settings,
    );
  }
}
