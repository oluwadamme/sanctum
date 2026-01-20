import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/providers/user_provider.dart';
import '../../../core/providers/bible_provider.dart';
import '../../../core/providers/prayer_provider.dart';

/// Home screen showing daily progress and quick actions.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userProvider);
    final bibleState = ref.watch(bibleProvider);
    final prayerState = ref.watch(prayerProvider);

    final settings = user?.settings;
    final bibleGoal = settings?.dailyBibleMinutes ?? 15;
    final prayerGoal = settings?.dailyPrayerMinutes ?? 10;

    final bibleProgress = bibleGoal > 0 ? (bibleState.minutesReadToday / bibleGoal).clamp(0.0, 1.0) : 0.0;
    final prayerProgress = prayerGoal > 0 ? (prayerState.minutesPrayedToday / prayerGoal).clamp(0.0, 1.0) : 0.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sanctum'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Greeting
              Text(
                'Good ${_getGreeting()}',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'Discipline before distraction',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 32),

              // Progress cards
              Row(
                children: [
                  Expanded(
                    child: _ProgressCard(
                      title: 'Bible',
                      progress: bibleProgress,
                      target: '$bibleGoal min',
                      icon: Icons.menu_book_outlined,
                      onTap: () => context.push('/bible'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _ProgressCard(
                      title: 'Prayer',
                      progress: prayerProgress,
                      target: '$prayerGoal min',
                      icon: Icons.self_improvement_outlined,
                      onTap: () => context.push('/prayer'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Streak card
              _StreakCard(
                currentStreak: 0, // Streak tracking not yet implemented
              ),
              const SizedBox(height: 32),

              // Quick actions
              Text(
                'Start Session',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _ActionButton(
                      label: 'Read Bible',
                      icon: Icons.menu_book_outlined,
                      onPressed: () => context.push('/bible/read'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _ActionButton(
                      label: 'Pray',
                      icon: Icons.self_improvement_outlined,
                      onPressed: () => context.push('/prayer'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Morning';
    if (hour < 17) return 'Afternoon';
    return 'Evening';
  }
}

class _ProgressCard extends StatelessWidget {
  final String title;
  final double progress;
  final String target;
  final IconData icon;
  final VoidCallback? onTap;

  const _ProgressCard({
    required this.title,
    required this.progress,
    required this.target,
    required this.icon,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: AppTheme.primary, size: 24),
                const Spacer(),
                Text(
                  target,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress,
                backgroundColor: AppTheme.secondary.withValues(alpha: 0.3),
                valueColor: const AlwaysStoppedAnimation(AppTheme.primary),
                minHeight: 6,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${(progress * 100).toInt()}% complete',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _StreakCard extends StatelessWidget {
  final int currentStreak;

  const _StreakCard({required this.currentStreak});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(
            Icons.local_fire_department,
            color: AppTheme.accent,
            size: 32,
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$currentStreak day streak',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              Text(
                currentStreak == 0 
                    ? 'Complete a session to start'
                    : 'Keep it going!',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback? onPressed;

  const _ActionButton({
    required this.label,
    required this.icon,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 20),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 8),
          Text(label),
        ],
      ),
    );
  }
}
