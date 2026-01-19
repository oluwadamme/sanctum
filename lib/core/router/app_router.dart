import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/home/screens/home_screen.dart';
import '../../features/bible/screens/bible_screen.dart';
import '../../features/bible/screens/reading_session_screen.dart';
import '../../features/prayer/screens/prayer_session_screen.dart';
import '../../features/settings/screens/settings_screen.dart';
import '../../features/settings/screens/permissions_screen.dart';
import '../../features/cooldown/screens/cooldown_screen.dart';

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
        path: '/settings',
        name: 'settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(path: '/permissions', name: 'permissions', builder: (context, state) => const PermissionsScreen()),
      GoRoute(path: '/cooldown', name: 'cooldown', builder: (context, state) => const CooldownScreen()),
    ],
  );
}
