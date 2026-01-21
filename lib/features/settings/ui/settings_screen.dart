import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/providers/user_provider.dart';
import '../../../core/providers/bible_provider.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/providers/rules_engine_provider.dart';
import '../../../core/models/rule.dart';

/// Settings screen for configuring discipline preferences.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userProvider);
    if (user == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    
    final settings = user.settings;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Guest mode indicator
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppTheme.primary.withValues(alpha: 0.2),
                  child: const Icon(Icons.person_outline, color: AppTheme.primary),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Guest User',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    Text(
                      'Data stored locally',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),

          // Discipline settings
          _SectionHeader(title: 'Discipline'),
          const SizedBox(height: 12),
          _SettingsTile(
            title: 'Strict Mode',
            subtitle: 'Prevent skipping sessions',
            trailing: Switch(
              value: settings.strictModeEnabled ?? false,
              activeThumbColor: AppTheme.primary,
              onChanged: (value) {
                ref.read(userProvider.notifier).updateSettings(settings.copyWith(strictModeEnabled: value));
              },
            ),
          ),
          _SettingsTile(
            title: 'Cooldown Enabled',
            subtitle: 'Apply cooldown on bypass attempts',
            trailing: Switch(
              value: settings.cooldownEnabled ?? false,
              activeThumbColor: AppTheme.primary,
              onChanged: (value) {
                ref.read(userProvider.notifier).updateSettings(settings.copyWith(cooldownEnabled: value));
              },
            ),
          ),
          const SizedBox(height: 24),

          // Lockdown Schedules
          _SectionHeader(title: 'Lockdown Schedules'),
          const SizedBox(height: 8),
          Text(
            'Apps will be locked until goals are met at these times. A reminder will be sent 10 minutes before each.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          ...ref
              .watch(rulesEngineProvider)
              .where((r) => r.trigger == RuleTrigger.scheduledLockdown)
              .map(
                (rule) => _ScheduleTile(
                  rule: rule,
                  onDelete: () => ref.read(rulesEngineProvider.notifier).deleteRule(rule.id),
                ),
              ),
          const SizedBox(height: 8),
          _ActionButton(
            label: 'Add Lockdown Time',
            icon: Icons.add_alarm,
            onPressed: () async {
              // Request notification permissions first since we rely on it now
              final granted = await NotificationService().requestPermissions();
              if (!granted) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Notification permissions are required for lockdown reminders')),
                  );
                }
              }

              if (context.mounted) {
                final TimeOfDay? picked = await showTimePicker(
                  context: context,
                  initialTime: const TimeOfDay(hour: 7, minute: 0),
                );
                if (picked != null) {
                  final hour = picked.hour.toString().padLeft(2, '0');
                  final minute = picked.minute.toString().padLeft(2, '0');
                  final timeStr = '$hour:$minute';

                  final newRule = Rule(
                    id: 'lockdown_$timeStr',
                    trigger: RuleTrigger.scheduledLockdown,
                    condition: 'time == $timeStr && daily_session_incomplete',
                    action: RuleAction.lockApps,
                    isActive: true,
                  );
                  await ref.read(rulesEngineProvider.notifier).saveRule(newRule);

                  // Also ensure there is an unlock rule if not already present
                  final rules = ref.read(rulesEngineProvider);
                  final hasUnlockRule = rules.any(
                    (r) => r.trigger == RuleTrigger.sessionCompleted && r.action == RuleAction.unlockApps,
                  );
                  if (!hasUnlockRule) {
                    await ref
                        .read(rulesEngineProvider.notifier)
                        .saveRule(
                          const Rule(
                            id: 'rule_unlock_on_completion',
                            trigger: RuleTrigger.sessionCompleted,
                            condition: 'daily_session_complete',
                            action: RuleAction.unlockApps,
                            isActive: true,
                          ),
                        );
                  }
                }
              }
            },
          ),
          const SizedBox(height: 24),

          // Daily goals
          _SectionHeader(title: 'Daily Goals'),
          const SizedBox(height: 12),
          _SliderTile(
            title: 'Bible Reading',
            value: settings.dailyBibleMinutes ?? 15,
            min: 5,
            max: 60,
            unit: 'min',
            onChanged: (value) {
              final newMinutes = value.round();
              ref.read(userProvider.notifier).updateSettings(settings.copyWith(dailyBibleMinutes: newMinutes));
              // Also sync bible provider immediately
              ref.read(bibleProvider.notifier).syncWithSettings(settings.copyWith(dailyBibleMinutes: newMinutes));
            },
          ),
          _SliderTile(
            title: 'Prayer Time',
            value: settings.dailyPrayerMinutes ?? 15,
            min: 5,
            max: 60,
            unit: 'min',
            onChanged: (value) {
              ref.read(userProvider.notifier).updateSettings(settings.copyWith(dailyPrayerMinutes: value.round()));
            },
          ),
          const SizedBox(height: 24),

          // Bible translation
          _SectionHeader(title: 'Bible Translation'),
          const SizedBox(height: 12),
          _TranslationSelector(
            selectedTranslation: settings.preferredTranslation ?? 'NKJV',
            onChanged: (value) {
              ref.read(userProvider.notifier).updateSettings(settings.copyWith(preferredTranslation: value));
              // Reload bible data if version changed
              ref.read(bibleProvider.notifier).reloadBible(value);
            },
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.headlineSmall,
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget trailing;

  const _SettingsTile({
    required this.title,
    required this.subtitle,
    required this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          trailing,
        ],
      ),
    );
  }
}

class _SliderTile extends StatelessWidget {
  final String title;
  final int value;
  final double min;
  final double max;
  final String unit;
  final ValueChanged<double> onChanged;

  const _SliderTile({
    required this.title,
    required this.value,
    required this.min,
    required this.max,
    required this.unit,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              Text(
                '$value $unit',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppTheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: AppTheme.primary,
              inactiveTrackColor: AppTheme.secondary.withValues(alpha: 0.3),
              thumbColor: AppTheme.primary,
              overlayColor: AppTheme.primary.withValues(alpha: 0.1),
            ),
            child: Slider(
              value: value.toDouble(),
              min: min,
              max: max,
              divisions: (max - min).round(),
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}

class _TranslationSelector extends StatelessWidget {
  final String selectedTranslation;
  final ValueChanged<String> onChanged;

  const _TranslationSelector({
    required this.selectedTranslation,
    required this.onChanged,
  });

  static const translations = [
    ('nkjv', 'NKJV', 'New King James Version'),
    ('nlt', 'NLT', 'New Living Translation'),
    ('esv', 'ESV', 'English Standard Version'),
    ('niv', 'NIV', 'New International Version'),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: translations.map((t) {
        final (id, abbrev, name) = t;
        final isSelected = selectedTranslation == id;
        return GestureDetector(
          onTap: () => onChanged(id),
          child: Container(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppTheme.primary.withValues(alpha: 0.1)
                  : AppTheme.surface,
              borderRadius: BorderRadius.circular(12),
              border: isSelected
                  ? Border.all(color: AppTheme.primary, width: 2)
                  : null,
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppTheme.primary
                        : AppTheme.secondary.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    abbrev,
                    style: TextStyle(
                      color: isSelected ? Colors.white : AppTheme.textSecondary,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    name,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
                if (isSelected)
                  const Icon(Icons.check_circle, color: AppTheme.primary),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _ScheduleTile extends StatelessWidget {
  final Rule rule;
  final VoidCallback onDelete;

  const _ScheduleTile({required this.rule, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    // Extract time from condition "time == HH:mm && ..."
    final parts = rule.condition.split('==');
    final timeStr = parts.length > 1 ? parts[1].trim().split(' ')[0] : 'Error';

    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(12)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const Icon(Icons.lock_clock, color: AppTheme.primary, size: 20),
              const SizedBox(width: 12),
              Text(
                timeStr,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold, fontSize: 18),
              ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: AppTheme.error, size: 20),
            onPressed: onDelete,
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

  const _ActionButton({required this.label, required this.icon, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [Icon(icon, size: 20), const SizedBox(width: 8), Text(label)],
      ),
    );
  }
}
