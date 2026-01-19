import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import 'package:sanctum/core/providers/cooldown_provider.dart';

/// Cooldown overlay screen that blocks access during cooldown period.
class CooldownScreen extends ConsumerStatefulWidget {
  const CooldownScreen({super.key});

  @override
  ConsumerState<CooldownScreen> createState() => _CooldownScreenState();
}

class _CooldownScreenState extends ConsumerState<CooldownScreen> {
  @override
  Widget build(BuildContext context) {
    final cooldownState = ref.watch(cooldownProvider);

    // If cooldown ended, navigate back to home
    if (!cooldownState.isInCooldown) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          context.go('/');
        }
      });
    }

    final remainingMinutes = cooldownState.remainingSeconds ~/ 60;
    final remainingSeconds = cooldownState.remainingSeconds % 60;

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Icon
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.warning.withValues(alpha: 0.1),
                ),
                child: Icon(
                  Icons.hourglass_top,
                  size: 60,
                  color: AppTheme.warning,
                ),
              ),
              const SizedBox(height: 40),

              // Title
              Text(
                'Cooldown Active',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 16),

              // Reason
              if (cooldownState.activeCooldown != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    cooldownState.activeCooldown!.reason,
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                ),
              const SizedBox(height: 48),

              // Timer display
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 48,
                  vertical: 32,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  children: [
                    Text(
                      'Time Remaining',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        _TimeBlock(
                          value: remainingMinutes.toString().padLeft(2, '0'),
                          label: 'min',
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Text(
                            ':',
                            style: Theme.of(context)
                                .textTheme
                                .headlineLarge
                                ?.copyWith(
                                  fontSize: 48,
                                  fontWeight: FontWeight.w300,
                                ),
                          ),
                        ),
                        _TimeBlock(
                          value: remainingSeconds.toString().padLeft(2, '0'),
                          label: 'sec',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 48),

              // Message
              Text(
                'Take this time to reflect.\nRestricted apps are unavailable during cooldown.',
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const Spacer(),

              // Progress bar
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: cooldownState.activeCooldown != null
                      ? 1 -
                          (cooldownState.remainingSeconds /
                              (cooldownState.activeCooldown!.durationMinutes *
                                  60))
                      : 0,
                  backgroundColor: AppTheme.secondary.withValues(alpha: 0.2),
                  valueColor: AlwaysStoppedAnimation(AppTheme.warning),
                  minHeight: 8,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TimeBlock extends StatelessWidget {
  final String value;
  final String label;

  const _TimeBlock({
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                fontSize: 48,
                fontWeight: FontWeight.w600,
              ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
