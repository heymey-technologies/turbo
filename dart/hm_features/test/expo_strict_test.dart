// Release 2.1 (CLAUDE.md 10a item 5): the Expo Challenge is strict. Rules first, screen protection on while it
// runs, capture attempts counted and sent, pictures on questions and options.
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_features/hm_features.dart';
import 'package:hm_features/src/expo/application/screen_guard.dart';
import 'package:material_ui/material_ui.dart';

import 'expo_test.dart' show FakeExpoRepository, pick;
import 'support/fakes.dart';

class FakeScreenGuard implements ScreenGuard {
  final calls = <bool>[];
  VoidCallback? _onCapture;

  @override
  Future<void> protect(bool on) async => calls.add(on);

  @override
  set onCapture(VoidCallback? callback) => _onCapture = callback;

  void capture() => _onCapture?.call();
}

Future<FakeScreenGuard> pumpStrict(
  WidgetTester tester,
  FakeExpoRepository repo,
) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final guard = FakeScreenGuard();
  final h = Harness(
    extra: [
      expoRepositoryProvider.overrideWithValue(repo),
      screenGuardProvider.overrideWithValue(guard),
    ],
  );
  await tester.pumpWidget(h.app(const ExpoChallengeScreen()));
  await tester.pump();
  return guard;
}

void main() {
  testWidgets('rules come first; nothing is fetched until the learner starts', (
    tester,
  ) async {
    final repo = FakeExpoRepository();
    final guard = await pumpStrict(tester, repo);
    expect(find.byKey(const Key('expo-rules')), findsOneWidget);
    expect(
      find.textContaining('Screenshots and screen recording are blocked'),
      findsOneWidget,
    );
    expect(find.text('Question 1 of 10'), findsNothing);
    expect(guard.calls, [true]);

    await tester.tap(find.byKey(const Key('expo-start')));
    await tester.pump();
    await tester.pump();
    expect(find.text('Question 1 of 10'), findsOneWidget);
  });

  testWidgets(
    'a reported screenshot is counted, sent with the answers, and protection ends with the screen',
    (tester) async {
      final repo = FakeExpoRepository();
      final guard = await pumpStrict(tester, repo);
      await tester.tap(find.byKey(const Key('expo-start')));
      await tester.pump();
      await tester.pump();

      guard.capture();
      await tester.pump();
      expect(
        find.textContaining('A screenshot or screen recording was detected'),
        findsOneWidget,
      );

      for (var i = 1; i <= 10; i++) {
        await pick(tester, 'a');
      }
      await tester.pumpAndSettle();
      expect(repo.lastScreenCaptures, 1);

      await tester.pumpWidget(const SizedBox());
      expect(guard.calls, [true, false]);
    },
  );

  test('pictures on questions and options are read from the reply', () {
    final c = ExpoJson.challenge({
      'challengeId': 'c-1',
      'secondsPerQuestion': 20,
      'examCode': 'ssc-cgl',
      'questions': [
        {
          'id': 'q1',
          'stem': 'Which figure completes the pattern?',
          'imageUrl': 'https://cdn.heymey.app/x/pattern.png',
          'imageAlt': 'Three squares, each with one more dot',
          'options': [
            {
              'id': 'a',
              'text': '',
              'imageUrl': 'https://cdn.heymey.app/x/a.png',
              'imageAlt': 'A square with four dots',
            },
          ],
        },
      ],
    });
    expect(c.examCode, 'ssc-cgl');
    expect(
      c.questions.single.imageAlt,
      'Three squares, each with one more dot',
    );
    expect(c.questions.single.options.single.text, '');
    expect(
      c.questions.single.options.single.imageUrl,
      'https://cdn.heymey.app/x/a.png',
    );
  });
}
