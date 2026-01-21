import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sanctum/core/providers/cooldown_provider.dart';
import 'package:sanctum/core/models/cooldown.dart';
import 'package:sanctum/core/services/hive_service.dart';

class MockHiveService extends Mock implements HiveService {}

void main() {
  late MockHiveService mockStorage;

  setUpAll(() {
    registerFallbackValue(Cooldown.start(id: '0', durationMinutes: 0, reason: ''));
  });

  setUp(() {
    mockStorage = MockHiveService();
    // Default mock behavior for constructor call (_loadFromStorage)
    when(() => mockStorage.load<Cooldown>(any(), any())).thenReturn(null);
  });

  group('CooldownNotifier', () {
    test('initializes with no active cooldown if storage is empty', () {
      final notifier = CooldownNotifier(mockStorage);
      expect(notifier.state.isInCooldown, false);
      expect(notifier.state.activeCooldown, isNull);
    });

    test('initializes with active cooldown if found in storage and not expired', () {
      final cooldown = Cooldown(
        id: '1',
        startTime: DateTime.now(),
        durationMinutes: 10,
        reason: 'Test',
        isActive: true,
      );
      when(() => mockStorage.load<Cooldown>(any(), any())).thenReturn(cooldown);

      final notifier = CooldownNotifier(mockStorage);
      expect(notifier.state.isInCooldown, true);
      expect(notifier.state.activeCooldown, cooldown);
    });

    test('cleans up expired cooldown on initialization', () {
      final expiredCooldown = Cooldown(
        id: '1',
        startTime: DateTime.now().subtract(const Duration(minutes: 20)),
        durationMinutes: 10,
        reason: 'Test',
        isActive: true,
      );
      when(() => mockStorage.load<Cooldown>(any(), any())).thenReturn(expiredCooldown);
      when(() => mockStorage.delete(any())).thenAnswer((_) async {});

      final notifier = CooldownNotifier(mockStorage);
      expect(notifier.state.isInCooldown, false);
      verify(() => mockStorage.delete(any())).called(1);
    });

    test('startCooldown saves and updates state', () async {
      when(() => mockStorage.save<Cooldown>(any(), any(), any())).thenAnswer((_) async {});

      final notifier = CooldownNotifier(mockStorage);
      await notifier.startCooldown(reason: CooldownReason.bypassAttempt, durationMinutes: 10);

      expect(notifier.state.isInCooldown, true);
      expect(notifier.state.activeCooldown, isNotNull);
      expect(notifier.state.activeCooldown!.reason, CooldownReason.bypassAttempt.description);
      verify(() => mockStorage.save<Cooldown>(any(), any(), any())).called(1);
    });
  });
}
