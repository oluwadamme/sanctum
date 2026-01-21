import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sanctum/core/models/user.dart';
import 'package:sanctum/core/models/user_settings.dart';
import 'package:sanctum/core/services/hive_service.dart';

/// Notifier for managing user data and settings.
class UserNotifier extends StateNotifier<User?> {
  final HiveService _storage;

  UserNotifier(this._storage) : super(null) {
    _loadUser();
  }

  void _loadUser() {
    final user = _storage.load<User>(
      'user',
      (json) => User.fromJson(json),
    );
    state = user ?? User.guest();
  }

  Future<void> updateSettings(UserSettings settings) async {
    final currentUser = state ?? User.guest();
    final updatedUser = currentUser.copyWith(settings: settings);
    state = updatedUser;
    await _storage.save('user', state!, (u) => u.toJson());
  }
}

/// Provider for user state.
final userProvider = StateNotifierProvider<UserNotifier, User?>((ref) {
  final storage = ref.watch(hiveServiceProvider);
  return UserNotifier(storage);
});
