import 'dart:developer' show log;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sanctum/core/models/rule.dart';
import 'package:sanctum/core/repositories/rules_repository.dart';
import 'package:sanctum/core/providers/bible_provider.dart';
import 'package:sanctum/core/providers/prayer_provider.dart';
import 'package:sanctum/core/providers/stats_provider.dart';
import 'package:sanctum/core/providers/app_blocking_provider.dart';
import 'package:sanctum/core/services/notification_service.dart';

/// Notifier for evaluating and executing rules.
class RulesEngineNotifier extends StateNotifier<List<Rule>> {
  final RulesRepository _repository;
  final Ref _ref;

  RulesEngineNotifier(this._repository, this._ref) : super([]) {
    _loadRules();
    _startScheduledTask();
    _listenToGoals();

    // Check once immediately on startup
    Future.microtask(() => _checkScheduledLockdowns());
  }

  void _listenToGoals() {
    // Re-sync notifications when goals are completed
    _ref.listen(bibleProvider, (previous, next) {
      if (previous?.isDailyGoalReached != next.isDailyGoalReached) {
        _syncScheduledNotifications();
      }
    });
    _ref.listen(prayerProvider, (previous, next) {
      if (previous?.isDailyGoalReached != next.isDailyGoalReached) {
        _syncScheduledNotifications();
      }
    });
  }

  void _startScheduledTask() {
    // Check for scheduled lockdowns every minute
    Stream.periodic(const Duration(minutes: 1)).listen((_) {
      _checkScheduledLockdowns();
    });
  }

  Future<void> _syncScheduledNotifications() async {
    logfn('Syncing scheduled notifications...');
    // Clear existing reminders first
    await NotificationService().cancelAllReminders();

    // If goals are already met, don't schedule any more reminders for today
    final bibleState = _ref.read(bibleProvider);
    final prayerState = _ref.read(prayerProvider);

    logfn('Goal status: bible=${bibleState.isDailyGoalReached}, prayer=${prayerState.isDailyGoalReached}');

    if (bibleState.isDailyGoalReached && prayerState.isDailyGoalReached) {
      logfn('All goals met, skipping reminder scheduling.');
      return;
    }

    final lockdownRules = state.where((r) => r.isActive && r.trigger == RuleTrigger.scheduledLockdown).toList();
    logfn('Found ${lockdownRules.length} active lockdown rules.');

    for (final rule in lockdownRules) {
      // Parse time from condition "time == HH:mm"
      final match = RegExp(r'time == (\d{2}:\d{2})').firstMatch(rule.condition);
      if (match != null) {
        final timeStr = match.group(1)!;
        final parts = timeStr.split(':');
        var hour = int.parse(parts[0]);
        var minute = int.parse(parts[1]);

        // Subtract 10 minutes
        var reminderTime = DateTime(2024, 1, 1, hour, minute).subtract(const Duration(minutes: 10));

        // Use a stable, positive 32-bit ID for Android
        final notificationId = rule.id.hashCode.abs() % 100000;

        logfn(
          'Scheduling reminder: rule=${rule.id}, id=$notificationId, time=${reminderTime.hour}:${reminderTime.minute}',
        );

        await NotificationService().scheduleLockdownReminder(
          notificationId,
          'Lockdown in 10 minutes',
          'Sanctum will lock other apps in 10 minutes. Complete your goals now to stay unlocked!',
          reminderTime.hour,
          reminderTime.minute,
        );
      } else {
        logfn('Could not parse time from rule: ${rule.condition}');
      }
    }
  }

  Future<void> _checkScheduledLockdowns() async {
    final now = DateTime.now();
    final timeString = "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}";

    logfn('Checking scheduled lockdowns for $timeString...');
    logfn(
      'Current state rules: ${state.map((r) => '${r.id}(${r.trigger}, active=${r.isActive}, condition=${r.condition})').join(', ')}',
    );

    // Evaluate rules that trigger at this specific time
    final activeRules = state
        .where(
          (rule) =>
              rule.isActive && rule.trigger == RuleTrigger.scheduledLockdown && rule.condition.contains(timeString),
        )
        .toList();

    logfn('Found ${activeRules.length} rules matching time $timeString');

    for (final rule in activeRules) {
      logfn('Evaluating rule: ${rule.id} with condition: ${rule.condition}');
      final shouldExecute = await _evaluateCondition(rule.condition);
      logfn('Condition evaluation result for ${rule.id}: $shouldExecute');

      if (shouldExecute) {
        logfn('Executing action ${rule.action} for rule ${rule.id}');
        await _executeAction(rule.action);
      }
    }
  }

  void _loadRules() {
    state = _repository.getRules();
    logfn('Rules loaded from storage: ${state.length} rules found.');
    _syncScheduledNotifications();
  }

  /// Trigger rule evaluation for a specific trigger.
  Future<void> evaluateTrigger(RuleTrigger trigger) async {
    logfn('Evaluating triggers for: $trigger');
    final activeRules = state.where((rule) => rule.isActive && rule.trigger == trigger).toList();
    logfn('Found ${activeRules.length} active rules for trigger $trigger');
    
    for (final rule in activeRules) {
      logfn('Evaluating rule: ${rule.id}');
      final shouldExecute = await _evaluateCondition(rule.condition);
      logfn('Condition result for ${rule.id}: $shouldExecute');
      
      if (shouldExecute) {
        logfn('Executing action ${rule.action} for rule ${rule.id}');
        await _executeAction(rule.action);
      }
    }
  }

  /// Evaluate a condition string like "bible_minutes < 15".
  Future<bool> _evaluateCondition(String condition) async {
    // Basic parser for Phase 1/2
    final parts = condition.split(' ');
    
    if (condition == 'daily_session_incomplete') {
      final bibleCompleted = _ref.read(bibleProvider).isDailyGoalReached;
      final prayerCompleted = _ref.read(prayerProvider).isDailyGoalReached;
      return !bibleCompleted || !prayerCompleted;
    }

    if (condition == 'daily_session_complete') {
      final bibleCompleted = _ref.read(bibleProvider).isDailyGoalReached;
      final prayerCompleted = _ref.read(prayerProvider).isDailyGoalReached;
      return bibleCompleted && prayerCompleted;
    }

    // Handle time-based conditions like "time == 07:00 && bible_minutes < 15"
    if (condition.contains('time ==')) {
      final now = DateTime.now();
      final currentTime = "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}";
      if (!condition.contains(currentTime)) return false;

      // If it has other conditions joined with &&, evaluate them
      if (condition.contains('&&')) {
        final otherConditions = condition.split('&&').where((c) => !c.contains('time ==')).join('&&').trim();
        return _evaluateCondition(otherConditions);
      }
      return true;
    }

    if (parts.length == 3) {
      final key = parts[0];
      final operator = parts[1];
      final value = int.tryParse(parts[2]) ?? 0;

      int? actualValue;
      if (key == 'bible_minutes') {
        actualValue = _ref.read(statsProvider).todayStats.bibleMinutes;
      } else if (key == 'prayer_minutes') {
        actualValue = _ref.read(statsProvider).todayStats.prayerMinutes;
      } else if (key == 'total_focus_minutes') {
        actualValue = _ref.read(statsProvider).todayStats.focusMinutes;
      }

      if (actualValue != null) {
        switch (operator) {
          case '<': return actualValue < value;
          case '>': return actualValue > value;
          case '==': return actualValue == value;
          case '<=': return actualValue <= value;
          case '>=': return actualValue >= value;
        }
      }
    }
    
    return false;
  }

  /// Execute a specific action.
  Future<void> _executeAction(RuleAction action) async {
    switch (action) {
      case RuleAction.lockApps:
        await NotificationService().showNotification(
          'Lockdown Active',
          'Spiritual goals not met. Other apps are now locked.',
        );
        await _ref.read(appBlockingProvider.notifier).blockAllApps();
        await _ref.read(appBlockingProvider.notifier).startMonitoring();
        break;
      case RuleAction.startFocusSession:
        // Focus mode handling (Handled by FocusProvider usually)
        break;
      case RuleAction.startCooldown:
        // Trigger cooldown (Handled by CooldownProvider)
        break;
      case RuleAction.showReminder:
        // Show notification or overlay reminder
        break;
      case RuleAction.unlockApps:
        await NotificationService().showNotification(
          'Lockdown Lifted',
          'Well done! Your spiritual goals are complete. Apps unlocked.',
        );
        await _ref.read(appBlockingProvider.notifier).unblockAllApps();
        await _ref.read(appBlockingProvider.notifier).stopMonitoring();
        break;
    }
}

  /// Add or update a rule.
  Future<void> saveRule(Rule rule) async {
    logfn('Saving rule: ${rule.id}');
    await _repository.saveRule(rule);
    _loadRules();
    await _syncScheduledNotifications();
  }

  /// Delete a rule.
  Future<void> deleteRule(String id) async {
    logfn('Deleting rule: $id');
    await _repository.deleteRule(id);
    _loadRules();
    await _syncScheduledNotifications();
  }
}

/// Provider for rules engine state.
final rulesEngineProvider = StateNotifierProvider<RulesEngineNotifier, List<Rule>>((ref) {
  final repository = ref.watch(rulesRepositoryProvider);
  return RulesEngineNotifier(repository, ref);
});

void logfn(Object? obj) {
  if (kDebugMode) {
    log(obj.toString());
  }
}
