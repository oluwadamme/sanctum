import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/home/ui/home_screen.dart';
import '../../features/bible/ui/bible_screen.dart';
import '../../features/bible/ui/reading_session_screen.dart';
import '../../features/prayer/ui/prayer_session_screen.dart';
import '../../features/prayer/ui/journal_history_screen.dart';
import '../../features/settings/ui/settings_screen.dart';
import '../../features/settings/ui/permissions_screen.dart';
import '../../features/cooldown/ui/cooldown_screen.dart';

/// App router configuration using GoRouter.
class AppRouter {
  AppRouter._();

  static final GlobalKey<NavigatorState> _rootNavigatorKey =
      GlobalKey<NavigatorState>(debugLabel: 'root');

  static final GoRouter router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/',
    debugLogDiagnostics: true,
    routes: [
      GoRoute(
        path: '/',
        name: 'home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/bible',
        name: 'bible',
        builder: (context, state) => const BibleScreen(),
      ),
      GoRoute(
        path: '/bible/read',
        name: 'bible-read',
        builder: (context, state) => const ReadingSessionScreen(),
      ),
      GoRoute(
        path: '/prayer',
        name: 'prayer',
        builder: (context, state) => const PrayerSessionScreen(),
      ),
      GoRoute(
        path: '/prayer/history',
        name: 'prayer-history',
        builder: (context, state) => const JournalHistoryScreen(),
      ),
      GoRoute(
        path: '/settings',
        name: 'settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(path: '/permissions', name: 'permissions', builder: (context, state) => const PermissionsScreen()),
      GoRoute(path: '/cooldown', name: 'cooldown', builder: (context, state) => const CooldownScreen()),
    ],
  );
}
