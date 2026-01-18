import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:sanctum/app.dart';

void main() {
  testWidgets('Home screen renders correctly', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const ProviderScope(child: App()));

    // Verify that the home screen renders.
    expect(find.text('Sanctum'), findsOneWidget);
    expect(find.text('Discipline before distraction'), findsOneWidget);
  });
}
