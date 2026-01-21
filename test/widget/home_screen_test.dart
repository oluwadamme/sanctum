import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sanctum/features/home/ui/home_screen.dart';
import 'package:sanctum/core/providers/user_provider.dart';
import 'package:sanctum/core/providers/bible_provider.dart';
import 'package:sanctum/core/providers/prayer_provider.dart';
import 'package:sanctum/core/models/user.dart';
import 'package:sanctum/core/models/prayer_models.dart';
import 'package:sanctum/core/services/hive_service.dart';

class MockHiveService extends Mock implements HiveService {}

class MockUserNotifier extends UserNotifier with Mock {
  MockUserNotifier(super.storage);
}

class MockBibleNotifier extends BibleNotifier with Mock {
  MockBibleNotifier(super.storage);
  
  @override
  Future<void> loadBible({String version = 'nkjv'}) async {}
}

class MockPrayerNotifier extends PrayerNotifier with Mock {
  MockPrayerNotifier(super.storage);
}

void main() {
  late MockHiveService mockStorage;

  setUpAll(() {
    registerFallbackValue(User.guest());
  });

  setUp(() {
    mockStorage = MockHiveService();
    // Use any(that: ...) or just specific mocks for the types used in constructors
    when(() => mockStorage.load<User>(any(), any())).thenReturn(User.guest());
    when(() => mockStorage.load<int>(any(), any())).thenReturn(10);
    
    // PrayerNotifier calls loadList<PrayerEntry>
    when(() => mockStorage.loadList<PrayerEntry>(any(), any())).thenReturn([]);
    // RulesRepository might call loadList<Rule> if it were used, etc.
  });

  testWidgets('HomeScreen renders with correct progress', (WidgetTester tester) async {
    final userNotifier = MockUserNotifier(mockStorage);
    final bibleNotifier = MockBibleNotifier(mockStorage);
    final prayerNotifier = MockPrayerNotifier(mockStorage);

    // Initial states
    userNotifier.state = User.guest();
    bibleNotifier.state = const BibleState(minutesReadToday: 5, dailyGoalMinutes: 15);
    prayerNotifier.state = const PrayerState(minutesPrayedToday: 2, dailyGoalMinutes: 10);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          userProvider.overrideWith((ref) => userNotifier),
          bibleProvider.overrideWith((ref) => bibleNotifier),
          prayerProvider.overrideWith((ref) => prayerNotifier),
        ],
        child: const MaterialApp(home: HomeScreen()),
      ),
    );

    expect(find.text('Sanctum'), findsOneWidget);
    expect(find.text('Bible'), findsOneWidget);
    expect(find.text('Prayer'), findsOneWidget);
    expect(find.text('33% complete'), findsOneWidget); // 5/15
    expect(find.text('20% complete'), findsOneWidget); // 2/10
  });
}
