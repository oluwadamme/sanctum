import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sanctum/features/settings/ui/settings_screen.dart';
import 'package:sanctum/core/providers/user_provider.dart';
import 'package:sanctum/core/providers/bible_provider.dart';
import 'package:sanctum/core/models/user.dart';
import 'package:sanctum/core/models/user_settings.dart';

class MockUserNotifier extends StateNotifier<User?> with Mock implements UserNotifier {
  MockUserNotifier(super.state);
}

class MockBibleNotifier extends StateNotifier<BibleState> with Mock implements BibleNotifier {
  MockBibleNotifier(super.state);
}

void main() {
  setUpAll(() {
    registerFallbackValue(const UserSettings(preferredTranslation: 'nkjv'));
  });

  testWidgets('SettingsScreen displays current settings', (WidgetTester tester) async {
    final user = User.guest().copyWith(
      settings: User.guest().settings.copyWith(
        strictModeEnabled: true,
      ),
    );
    final userNotifier = MockUserNotifier(user);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          userProvider.overrideWith((ref) => userNotifier),
          bibleProvider.overrideWith((ref) => MockBibleNotifier(const BibleState())),
        ],
        child: const MaterialApp(home: SettingsScreen()),
      ),
    );

    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Strict Mode'), findsOneWidget);
    
    final switchFinder = find.byType(Switch).first;
    expect(tester.widget<Switch>(switchFinder).value, isTrue);
  });

  testWidgets('Toggling strict mode calls updateSettings', (WidgetTester tester) async {
    final userNotifier = MockUserNotifier(User.guest());
    
    when(() => userNotifier.updateSettings(any())).thenAnswer((_) async {});

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          userProvider.overrideWith((ref) => userNotifier),
          bibleProvider.overrideWith((ref) => MockBibleNotifier(const BibleState())),
        ],
        child: const MaterialApp(home: SettingsScreen()),
      ),
    );

    final switchFinder = find.byType(Switch).first;
    await tester.tap(switchFinder);
    await tester.pump();

    verify(() => userNotifier.updateSettings(any())).called(1);
  });
}
