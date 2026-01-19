import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import 'package:sanctum/core/providers/app_blocking_provider.dart';

/// Screen to guide users through enabling required permissions.
class PermissionsScreen extends ConsumerStatefulWidget {
  const PermissionsScreen({super.key});

  @override
  ConsumerState<PermissionsScreen> createState() => _PermissionsScreenState();
}

class _PermissionsScreenState extends ConsumerState<PermissionsScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Refresh permissions when returning from settings
    if (state == AppLifecycleState.resumed) {
      ref.read(appBlockingProvider.notifier).refreshPermissions();
    }
  }

  @override
  Widget build(BuildContext context) {
    final blockingState = ref.watch(appBlockingProvider);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Setup Required'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Enable Permissions',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'Sanctum needs these permissions to help you stay focused.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 32),

              // Usage Stats Permission
              _PermissionTile(
                icon: Icons.bar_chart,
                title: 'Usage Access',
                description: 'Track screen time and app usage',
                isGranted: blockingState.hasUsageStatsPermission,
                onRequest: () {
                  ref
                      .read(appBlockingProvider.notifier)
                      .requestUsageStatsPermission();
                },
              ),
              const SizedBox(height: 16),

              // Accessibility Permission
              _PermissionTile(
                icon: Icons.accessibility_new,
                title: 'Accessibility Service',
                description: 'Monitor app launches during focus mode',
                isGranted: blockingState.hasAccessibilityPermission,
                onRequest: () {
                  ref
                      .read(appBlockingProvider.notifier)
                      .requestAccessibilityPermission();
                },
              ),
              const SizedBox(height: 16),

              // DND Permission
              _PermissionTile(
                icon: Icons.do_not_disturb_on,
                title: 'Do Not Disturb',
                description: 'Silence notifications during sessions',
                isGranted: blockingState.hasNotificationPolicyPermission,
                onRequest: () {
                  ref.read(appBlockingProvider.notifier).requestNotificationPolicyPermission();
                },
              ),
              const Spacer(),

              // Status indicator
              if (blockingState.hasAllPermissions)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.success.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.check_circle, color: AppTheme.success),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'All permissions granted! You\'re ready to go.',
                          style: TextStyle(color: AppTheme.success),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 16),

              // Continue button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: blockingState.hasAllPermissions
                      ? () => context.go('/')
                      : null,
                  child: const Text('Continue'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PermissionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final bool isGranted;
  final VoidCallback onRequest;

  const _PermissionTile({
    required this.icon,
    required this.title,
    required this.description,
    required this.isGranted,
    required this.onRequest,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isGranted
            ? AppTheme.success.withValues(alpha: 0.1)
            : AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: isGranted
            ? Border.all(color: AppTheme.success, width: 2)
            : null,
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: isGranted
                  ? AppTheme.success.withValues(alpha: 0.2)
                  : AppTheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: isGranted ? AppTheme.success : AppTheme.primary,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                Text(
                  description,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          if (isGranted)
            const Icon(Icons.check_circle, color: AppTheme.success)
          else
            TextButton(
              onPressed: onRequest,
              child: const Text('Enable'),
            ),
        ],
      ),
    );
  }
}
