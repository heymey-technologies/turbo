import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_core/hm_core.dart';
import 'package:heymey_mobile/main.dart';

StoredTokens get _tokens => StoredTokens(
  accessToken: 'a',
  refreshToken: 'r-0123456789012345678',
  accessTokenExpiresAt: DateTime.utc(2026, 10, 20),
);

Widget _app(TokenStore tokens) => ProviderScope(
  retry: (_, _) => null,
  overrides: [
    tokenStoreProvider.overrideWithValue(tokens),
    secureKeyValueProvider.overrideWithValue(MemoryKeyValue()),
  ],
  child: const HeyMeyApp(),
);

/// R22: the "How HeyMey works" guide owns the first visit and marks Today's story as seen, so only the guide has to be skipped.
Future<void> _skipStory(WidgetTester tester) async {
  expect(find.byKey(const Key("guide-skip")), findsOneWidget);
  await tester.tap(find.byKey(const Key("guide-skip")));
  await tester.pumpAndSettle();
  expect(find.text("This is Today"), findsNothing);
}

void main() {
  testWidgets(
    'signed in: the bar shows Today, Map, Create, Alerts and Play, and no Me tab (plan v2 §4)',
    (tester) async {
      await tester.pumpWidget(_app(MemoryTokenStore(_tokens)));
      await tester.pumpAndSettle();
      await _skipStory(tester);
      for (final tab in ['Today', 'Map', 'Create', 'Alerts', 'Play']) {
        expect(find.text(tab), findsWidgets);
      }
      expect(find.text('Me'), findsNothing, reason: 'the Me tab is removed');
      expect(find.text('Open Study Map'), findsOneWidget);

      await tester.tap(find.text('Play'));
      await tester.pumpAndSettle();
      expect(find.text('Daily Spin'), findsOneWidget);
    },
  );

  testWidgets('signed in: the profile photo on Today opens the side sheet', (
    tester,
  ) async {
    await tester.pumpWidget(_app(MemoryTokenStore(_tokens)));
    await tester.pumpAndSettle();
    await _skipStory(tester);
    expect(find.byKey(const Key('sheet-profile')), findsNothing);
    await tester.tap(find.byKey(const Key('home-avatar')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('sheet-profile')), findsOneWidget);
  });

  testWidgets('signed out: onboarding starts with the date of birth', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 3200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app(MemoryTokenStore()));
    await tester.pumpAndSettle();
    // Stall flow: the Expo Challenge welcome comes first; "Set up my account" leads to onboarding.
    expect(find.text('Play the Expo Challenge'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('expo-welcome-skip')));
    await tester.tap(find.byKey(const Key('expo-welcome-skip')));
    await tester.pumpAndSettle();
    // The four story cards come next (BOLT-0117); Skip goes straight to the first step.
    expect(find.text('Every topic is a lamp'), findsOneWidget);
    await tester.tap(find.byKey(const Key('story-intro-skip')));
    await tester.pumpAndSettle();
    expect(find.text("Let's find your exams"), findsOneWidget);
    expect(find.text('Today'), findsNothing);
  });
}
