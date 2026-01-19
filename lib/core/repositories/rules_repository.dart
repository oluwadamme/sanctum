import 'package:sanctum/core/models/rule.dart';
import 'package:sanctum/core/services/hive_service.dart';

/// Repository for managing rules persistence.
class RulesRepository {
  static const String _key = 'rules';

  RulesRepository();

  /// Load all rules.
  List<Rule> getRules() {
    final rules = HiveService.loadList<Rule>(
      _key,
      (json) => Rule.fromJson(json),
    );
    
    // If no rules exist, return defaults
    if (rules.isEmpty) {
      return Rule.defaultRules();
    }
    
    return rules;
  }

  /// Save all rules.
  Future<void> saveRules(List<Rule> rules) async {
    await HiveService.saveList<Rule>(
      _key,
      rules,
      (rule) => rule.toJson(),
    );
  }

  /// Add or update a rule.
  Future<void> saveRule(Rule rule) async {
    final rules = getRules();
    final index = rules.indexWhere((r) => r.id == rule.id);
    if (index != -1) {
      rules[index] = rule;
    } else {
      rules.add(rule);
    }
    await saveRules(rules);
  }

  /// Delete a rule.
  Future<void> deleteRule(String id) async {
    final rules = getRules();
    rules.removeWhere((r) => r.id == id);
    await saveRules(rules);
  }
}
