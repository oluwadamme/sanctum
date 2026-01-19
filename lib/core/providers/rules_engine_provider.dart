import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sanctum/core/models/rule.dart';
import 'package:sanctum/core/repositories/rules_repository.dart';
import 'package:sanctum/core/providers/bible_provider.dart';
import 'package:sanctum/core/providers/prayer_provider.dart';
import 'package:sanctum/core/providers/stats_provider.dart';
import 'package:sanctum/core/providers/app_blocking_provider.dart';
import 'package:sanctum/core/services/hive_service.dart';

/// Notifier for evaluating and executing rules.
class RulesEngineNotifier extends StateNotifier<List<Rule>> {
  final RulesRepository _repository;
  final Ref _ref;

  RulesEngineNotifier(this._repository, this._ref) : super([]) {
    _loadRules();
  }

  void _loadRules() {
    state = _repository.getRules();
  }

  /// Trigger rule evaluation for a specific trigger.
  Future<void> evaluateTrigger(RuleTrigger trigger) async {
    final activeRules = state.where((rule) => rule.isActive && rule.trigger == trigger).toList();
    
    for (final rule in activeRules) {
      final shouldExecute = await _evaluateCondition(rule.condition);
      if (shouldExecute) {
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
    }
  }

  /// Add or update a rule.
  Future<void> saveRule(Rule rule) async {
    await _repository.saveRule(rule);
    _loadRules();
  }

  /// Delete a rule.
  Future<void> deleteRule(String id) async {
    await _repository.deleteRule(id);
    _loadRules();
  }
}

/// Provider for rules repository.
final rulesRepositoryProvider = Provider<RulesRepository>((ref) {
  return RulesRepository();
});

/// Provider for rules engine state.
final rulesEngineProvider = StateNotifierProvider<RulesEngineNotifier, List<Rule>>((ref) {
  final repository = ref.watch(rulesRepositoryProvider);
  return RulesEngineNotifier(repository, ref);
});

/// Mock provider for HiveService until it's fully integrated
final hiveServiceProvider = Provider<HiveService?>((ref) => null);
