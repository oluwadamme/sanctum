import 'package:json_annotation/json_annotation.dart';

part 'rule.g.dart';

/// Trigger types for rules engine.
enum RuleTrigger {
  @JsonValue('app_opened')
  appOpened,
  @JsonValue('screen_unlocked')
  screenUnlocked,
  @JsonValue('time_threshold_reached')
  timeThresholdReached,
  @JsonValue('session_completed')
  sessionCompleted,
}

/// Action types for rules engine.
enum RuleAction {
  @JsonValue('lock_apps')
  lockApps,
  @JsonValue('start_focus_session')
  startFocusSession,
  @JsonValue('start_cooldown')
  startCooldown,
  @JsonValue('show_reminder')
  showReminder,
}

/// A rule in the rules engine.
@JsonSerializable()
class Rule {
  final String id;
  final RuleTrigger trigger;
  final String condition;
  final RuleAction action;
  final bool isActive;

  const Rule({
    required this.id,
    required this.trigger,
    required this.condition,
    required this.action,
    required this.isActive,
  });

  factory Rule.fromJson(Map<String, dynamic> json) => _$RuleFromJson(json);
  Map<String, dynamic> toJson() => _$RuleToJson(this);

  Rule copyWith({
    String? id,
    RuleTrigger? trigger,
    String? condition,
    RuleAction? action,
    bool? isActive,
  }) {
    return Rule(
      id: id ?? this.id,
      trigger: trigger ?? this.trigger,
      condition: condition ?? this.condition,
      action: action ?? this.action,
      isActive: isActive ?? this.isActive,
    );
  }

  /// Default rules for the app.
  static List<Rule> defaultRules() {
    return [
      const Rule(
        id: 'rule_screen_time_exceeded',
        trigger: RuleTrigger.timeThresholdReached,
        condition: 'bible_minutes < 15',
        action: RuleAction.lockApps,
        isActive: true,
      ),
      const Rule(
        id: 'rule_app_opened_reminder',
        trigger: RuleTrigger.appOpened,
        condition: 'daily_session_incomplete',
        action: RuleAction.showReminder,
        isActive: true,
      ),
    ];
  }
}
