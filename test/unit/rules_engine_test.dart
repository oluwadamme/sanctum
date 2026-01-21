import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sanctum/core/providers/rules_engine_provider.dart';
import 'package:sanctum/core/models/rule.dart';
import 'package:sanctum/core/repositories/rules_repository.dart';
import 'package:sanctum/core/providers/bible_provider.dart';
import 'package:sanctum/core/providers/prayer_provider.dart';
import 'package:sanctum/core/providers/stats_provider.dart';
import 'package:sanctum/core/providers/app_blocking_provider.dart';
import 'package:sanctum/core/models/stats.dart';
import 'package:sanctum/core/models/usage_log.dart';

class MockRulesRepository extends Mock implements RulesRepository {}
class MockRef extends Mock implements Ref {}
class MockAppBlockingNotifier extends Mock implements AppBlockingNotifier {}

void main() {
  late MockRulesRepository mockRepository;
  late MockRef mockRef;
  late MockAppBlockingNotifier mockBlockingNotifier;

  setUp(() {
    mockRepository = MockRulesRepository();
    mockRef = MockRef();
    mockBlockingNotifier = MockAppBlockingNotifier();
    
    when(() => mockRepository.getRules()).thenReturn([]);
  });

  group('RulesEngineNotifier', () {
    test('initial state is loaded from repository', () {
      final rules = [
        const Rule(
          id: '1',
          trigger: RuleTrigger.appOpened,
          condition: 'true',
          action: RuleAction.lockApps,
          isActive: true,
        )
      ];
      when(() => mockRepository.getRules()).thenReturn(rules);

      final notifier = RulesEngineNotifier(mockRepository, mockRef);
      expect(notifier.state, rules);
    });

    test('evaluateTrigger executes lockApps action when condition (bible_minutes < 15) is met', () async {
      const rule = Rule(
        id: '1',
        trigger: RuleTrigger.appOpened,
        condition: 'bible_minutes < 15',
        action: RuleAction.lockApps,
        isActive: true,
      );
      
      when(() => mockRepository.getRules()).thenReturn([rule]);
      
      // Mock statsProvider
      final stats = Stats(
        todayStats: UsageLog(date: DateTime.now(), bibleMinutes: 10),
        currentStreak: 0,
        longestStreak: 0,
        totalBibleMinutes: 0,
        totalPrayerMinutes: 0,
        totalSessionsCompleted: 0,
      );
      when(() => mockRef.read(statsProvider)).thenReturn(stats);
      
      // Mock appBlockingProvider
      when(() => mockRef.read(appBlockingProvider.notifier)).thenReturn(mockBlockingNotifier);
      when(() => mockBlockingNotifier.blockAllApps()).thenAnswer((_) async {});
      when(() => mockBlockingNotifier.startMonitoring()).thenAnswer((_) async {});

      final notifier = RulesEngineNotifier(mockRepository, mockRef);
      await notifier.evaluateTrigger(RuleTrigger.appOpened);

      verify(() => mockBlockingNotifier.blockAllApps()).called(1);
    });

    test('evaluateTrigger does NOT execute action when condition is NOT met', () async {
      const rule = Rule(
        id: '1',
        trigger: RuleTrigger.appOpened,
        condition: 'bible_minutes < 15',
        action: RuleAction.lockApps,
        isActive: true,
      );
      
      when(() => mockRepository.getRules()).thenReturn([rule]);
      
      // Mock statsProvider with bible_minutes = 20 (>= 15)
      final stats = Stats(
        todayStats: UsageLog(date: DateTime.now(), bibleMinutes: 20),
        currentStreak: 0,
        longestStreak: 0,
        totalBibleMinutes: 0,
        totalPrayerMinutes: 0,
        totalSessionsCompleted: 0,
      );
      when(() => mockRef.read(statsProvider)).thenReturn(stats);

      final notifier = RulesEngineNotifier(mockRepository, mockRef);
      await notifier.evaluateTrigger(RuleTrigger.appOpened);

      verifyNever(() => mockBlockingNotifier.blockAllApps());
    });

    test('evaluateTrigger handles compound condition daily_session_incomplete', () async {
      const rule = Rule(
        id: '1',
        trigger: RuleTrigger.appOpened,
        condition: 'daily_session_incomplete',
        action: RuleAction.lockApps,
        isActive: true,
      );
      
      when(() => mockRepository.getRules()).thenReturn([rule]);
      
      // Mock bibleProvider and prayerProvider states
      const bibleState = BibleState(minutesReadToday: 5, dailyGoalMinutes: 15);
      const prayerState = PrayerState(minutesPrayedToday: 5, dailyGoalMinutes: 10);
      
      when(() => mockRef.read(bibleProvider)).thenReturn(bibleState);
      when(() => mockRef.read(prayerProvider)).thenReturn(prayerState);
      
      when(() => mockRef.read(appBlockingProvider.notifier)).thenReturn(mockBlockingNotifier);
      when(() => mockBlockingNotifier.blockAllApps()).thenAnswer((_) async {});
      when(() => mockBlockingNotifier.startMonitoring()).thenAnswer((_) async {});

      final notifier = RulesEngineNotifier(mockRepository, mockRef);
      await notifier.evaluateTrigger(RuleTrigger.appOpened);

      verify(() => mockBlockingNotifier.blockAllApps()).called(1);
    });
  });
}
