import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/hm_features.dart';
import 'package:material_ui/material_ui.dart';

/// Release 2.3 engagement screens at 100% and 200% text, light and dark. Canonical on Linux. Regenerate with:
/// flutter test --update-goldens test/engage_golden_test.dart
void main() {
  final now = DateTime.utc(2026, 12, 3, 6);

  final next = NextActions(
    primary: const NextAction(
      kind: NextActionKind.lesson,
      title: 'Fundamental rights',
      reason: 'Next step in your plan for today.',
      route: '/lesson/t1',
      minutes: 6,
      topicId: 't1',
    ),
    alternatives: const [
      NextAction(
        kind: NextActionKind.relight,
        title: 'Relight 3 lamps',
        reason: 'These lamps are dimming. A short recall keeps them bright.',
        route: '/relight',
        minutes: 6,
      ),
    ],
    quick: NextAction(
      kind: NextActionKind.quickRecall,
      title: '5 quick questions',
      reason: 'For a low-energy day: about two minutes, and it still counts.',
      route: quickRoute('tnpsc-group-4'),
      minutes: 2,
    ),
  );

  final screens = <(String, Widget Function())>[
    ('today_next', () => NextActionHero(next: next, onOpen: (_) {})),
    (
      'next_step',
      () => NextStepView(
        done: const ActivityDone(
          kind: ActivityKind.practice,
          headline: 'Session done',
          facts: [
            (value: '8 of 10', label: 'right'),
            (value: '2', label: 'topics to revise'),
          ],
        ),
        next: next,
        onOpen: (_) {},
        onDoneForToday: () {},
      ),
    ),
    ('notify_explainer', () => const NotifyExplainerView()),
    (
      'journey',
      () => JourneyBody(
        data: JourneyData(
          now: now,
          levels: const [
            LevelProgress('basics', 6, 8),
            LevelProgress('core', 3, 14),
            LevelProgress('advanced', 0, 9),
          ],
          gold: 1,
          level: 3,
          xp: 420,
          trophies: [
            (title: 'First lamp lit', at: DateTime.utc(2026, 11, 20)),
            (title: 'Ten checks passed', at: DateTime.utc(2026, 11, 28)),
          ],
          activeDays: const [
            '2026-11-20',
            '2026-11-21',
            '2026-11-24',
            '2026-11-28',
            '2026-12-01',
            '2026-12-03',
          ],
        ),
        onOpenMap: () {},
        onOpenTrophies: () {},
        onOpenSaved: () {},
        onOpenMistakes: () {},
        onOpenReports: () {},
      ),
    ),
  ];

  Future<void> pump(
    WidgetTester tester,
    Widget body,
    ThemeData theme, {
    double textScale = 1,
  }) async {
    tester.view.physicalSize = textScale > 1
        ? const Size(360, 2400)
        : const Size(412, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final scrolls = body is! JourneyBody;
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: theme,
          home: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(textScale)),
              child: Scaffold(
                body: SafeArea(
                  child: scrolls
                      ? SingleChildScrollView(
                          padding: const EdgeInsets.all(HmSpace.lg),
                          child: body,
                        )
                      : body,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final (screen, build) in screens) {
    for (final (theme, data) in [
      ('light', HmTheme.light()),
      ('dark', HmTheme.dark()),
    ]) {
      for (final scale in [1.0, 2.0]) {
        final tag = scale > 1 ? '_200' : '';
        testWidgets('engage $screen golden ($theme$tag)', (tester) async {
          await pump(tester, build(), data, textScale: scale);
          expect(tester.takeException(), isNull);
          await expectLater(
            find.byType(Scaffold),
            matchesGoldenFile('goldens/engage_${screen}_$theme$tag.png'),
          );
        });
      }
    }
  }
}
