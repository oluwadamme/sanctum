import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sanctum/core/models/user.dart';
import 'package:sanctum/core/models/user_settings.dart';
import 'package:sanctum/core/services/hive_service.dart';

/// Notifier for managing user data and settings.
class UserNotifier extends StateNotifier<User?> {
  UserNotifier() : super(null) {
    _loadUser();
  }

  void _loadUser() {
    final user = HiveService.load<User>(
      'user',
      (json) => User.fromJson(json),
    );
    state = user ?? User.guest();
  }

  Future<void> updateSettings(UserSettings settings) async {
    final currentUser = state ?? User.guest();
    final updatedUser = currentUser.copyWith(settings: settings);
    state = updatedUser;
    await HiveService.save('user', state!, (u) => u.toJson());
  }
}

/// Provider for user state.
final userProvider = StateNotifierProvider<UserNotifier, User?>((ref) {
  return UserNotifier();
});
