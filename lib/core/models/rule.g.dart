// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rule.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Rule _$RuleFromJson(Map<String, dynamic> json) => Rule(
  id: json['id'] as String,
  trigger: $enumDecode(_$RuleTriggerEnumMap, json['trigger']),
  condition: json['condition'] as String,
  action: $enumDecode(_$RuleActionEnumMap, json['action']),
  isActive: json['isActive'] as bool,
);

Map<String, dynamic> _$RuleToJson(Rule instance) => <String, dynamic>{
  'id': instance.id,
  'trigger': _$RuleTriggerEnumMap[instance.trigger]!,
  'condition': instance.condition,
  'action': _$RuleActionEnumMap[instance.action]!,
  'isActive': instance.isActive,
};

const _$RuleTriggerEnumMap = {
  RuleTrigger.appOpened: 'app_opened',
  RuleTrigger.screenUnlocked: 'screen_unlocked',
  RuleTrigger.timeThresholdReached: 'time_threshold_reached',
  RuleTrigger.sessionCompleted: 'session_completed',
  RuleTrigger.scheduledLockdown: 'scheduled_lockdown',
};

const _$RuleActionEnumMap = {
  RuleAction.lockApps: 'lock_apps',
  RuleAction.startFocusSession: 'start_focus_session',
  RuleAction.startCooldown: 'start_cooldown',
  RuleAction.showReminder: 'show_reminder',
  RuleAction.unlockApps: 'unlock_apps',
};
