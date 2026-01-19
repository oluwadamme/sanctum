import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import 'package:sanctum/core/providers/focus_provider.dart';

/// Full-screen overlay widget that blocks interaction during focus mode.
class FocusOverlay extends ConsumerWidget {
  final Widget child;

  const FocusOverlay({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final focusState = ref.watch(focusProvider);

    return Stack(
      children: [
        child,
        if (focusState.isActive)
          Positioned.fill(
            child: _FocusBlocker(state: focusState),
          ),
      ],
    );
  }
}

class _FocusBlocker extends ConsumerWidget {
  final FocusState state;

  const _FocusBlocker({required this.state});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        // Block back button during focus
        _showExitConfirmation(context, ref);
      },
      child: Material(
        color: AppTheme.background.withValues(alpha: 0.98),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Icon
                Icon(
                  state.sessionType == FocusSessionType.bible
                      ? Icons.menu_book
                      : Icons.self_improvement,
                  size: 64,
                  color: AppTheme.primary,
                ),
                const SizedBox(height: 24),

                // Title
                Text(
                  state.sessionType == FocusSessionType.bible
                      ? 'Bible Reading'
                      : 'Prayer Time',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  'Focus mode active',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 48),

                // Timer
                _CircularTimer(
                  elapsedSeconds: state.elapsedSeconds,
                  targetMinutes: state.targetMinutes,
                  progress: state.progress,
                ),
                const SizedBox(height: 48),

                // Complete button or status
                if (state.canComplete)
                  ElevatedButton(
                    onPressed: () {
                      ref.read(focusProvider.notifier).completeSession();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.success,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 48,
                        vertical: 16,
                      ),
                    ),
                    child: const Text('Complete Session'),
                  )
                else
                  Text(
                    '${state.targetMinutes - (state.elapsedSeconds ~/ 60)} min remaining',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                  ),
                const Spacer(),

                // Emergency exit
                TextButton(
                  onPressed: () => _showExitConfirmation(context, ref),
                  child: Text(
                    'Exit Early (Cooldown will apply)',
                    style: TextStyle(color: AppTheme.textHint),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showExitConfirmation(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Exit Session?'),
        content: const Text(
          'Exiting early will trigger a cooldown period.\n\n'
          'You won\'t be able to access restricted apps during cooldown.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Continue Session'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              ref.read(focusProvider.notifier).exitEarly();
            },
            style: TextButton.styleFrom(
              foregroundColor: AppTheme.error,
            ),
            child: const Text('Exit Anyway'),
          ),
        ],
      ),
    );
  }
}

class _CircularTimer extends StatelessWidget {
  final int elapsedSeconds;
  final int targetMinutes;
  final double progress;

  const _CircularTimer({
    required this.elapsedSeconds,
    required this.targetMinutes,
    required this.progress,
  });

  String get _formattedTime {
    final mins = elapsedSeconds ~/ 60;
    final secs = elapsedSeconds % 60;
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 200,
      height: 200,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 180,
            height: 180,
            child: CircularProgressIndicator(
              value: progress,
              strokeWidth: 10,
              backgroundColor: AppTheme.secondary.withValues(alpha: 0.2),
              valueColor: AlwaysStoppedAnimation(
                progress >= 1.0 ? AppTheme.success : AppTheme.primary,
              ),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _formattedTime,
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      fontSize: 36,
                      fontWeight: FontWeight.w600,
                    ),
              ),
              Text(
                'of $targetMinutes min',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
