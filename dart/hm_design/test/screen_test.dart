import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_design/hm_design.dart';

/// The uniform screen system and the level-up screen (plan v2 section 5).
void main() {
  Widget app(
    Widget child, {
    double textScale = 1,
    bool dark = false,
    bool calm = false,
    bool lite = false,
    bool reduceMotion = false,
  }) => MaterialApp(
    theme: dark ? HmTheme.dark() : HmTheme.light(),
    home: HmModes(
      calm: calm,
      lite: lite,
      child: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
            disableAnimations: reduceMotion,
          ),
          child: child,
        ),
      ),
    ),
  );

  group('HmScreen', () {
    testWidgets('shows the title, pads the content and limits its width', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1200, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        app(
          const HmScreen(
            title: 'Receipts',
            children: [SizedBox(key: Key('row'), height: 40)],
          ),
        ),
      );
      expect(find.text('Receipts'), findsOneWidget);
      final row = tester.getRect(find.byKey(const Key('row')));
      expect(row.width, kHmScreenMaxWidth - 2 * kHmScreenPadding);
      expect(row.left, (1200 - kHmScreenMaxWidth) / 2 + kHmScreenPadding);
    });

    testWidgets('pull to refresh calls onRefresh', (tester) async {
      var refreshed = 0;
      await tester.pumpWidget(
        app(
          HmScreen(
            title: 'Alerts',
            onRefresh: () async => refreshed++,
            children: const [Text('one')],
          ),
        ),
      );
      await tester.fling(find.text('one'), const Offset(0, 400), 1000);
      await tester.pumpAndSettle();
      expect(refreshed, 1);
    });

    testWidgets('a body screen and a pinned bottom bar', (tester) async {
      await tester.pumpWidget(
        app(
          HmScreen(
            title: 'Plan',
            body: const Text('body'),
            bottomBar: HmPrimaryButton(label: 'Save plan', onPressed: () {}),
          ),
        ),
      );
      expect(find.text('body'), findsOneWidget);
      expect(find.text('Save plan'), findsOneWidget);
    });
  });

  group('HmHero and HmSection', () {
    for (final scale in [1.0, 2.0]) {
      for (final dark in [false, true]) {
        testWidgets(
          'no overflow at ${(scale * 100).round()}% text, ${dark ? 'dark' : 'light'}',
          (tester) async {
            var tapped = 0;
            await tester.pumpWidget(
              app(
                HmScreen(
                  title: 'Readiness',
                  children: [
                    HmHero(
                      title: 'You are 42% ready',
                      subtitle: 'Light four more lamps this week.',
                      mood: HmMood.cheer,
                      actionLabel: 'Open Study Map',
                      actionKey: const Key('hero-action'),
                      onAction: () => tapped++,
                    ),
                    HmSection(
                      title: 'Subjects',
                      subtitle: 'Lamps lit per subject',
                      actionLabel: 'See all',
                      onAction: () {},
                      child: const Text('rows'),
                    ),
                  ],
                ),
                textScale: scale,
                dark: dark,
              ),
            );
            expect(tester.takeException(), isNull);
            await tester.ensureVisible(find.byKey(const Key('hero-action')));
            await tester.tap(find.byKey(const Key('hero-action')));
            expect(tapped, 1);
            expect(find.text('Subjects'), findsOneWidget);
          },
        );
      }
    }
  });

  group('states', () {
    testWidgets('error shows Mey oops and the retry action', (tester) async {
      var retried = 0;
      await tester.pumpWidget(
        app(
          Scaffold(
            body: HmErrorView(
              message: 'No internet.',
              onRetry: () => retried++,
            ),
          ),
        ),
      );
      final pic = tester.widget<HmMey>(find.byType(HmMey));
      expect(pic.pose, HmPic.meyOops);
      await tester.tap(find.text('Try again'));
      expect(retried, 1);
    });

    testWidgets('empty picks Mey from the mood, kind or art', (tester) async {
      await tester.pumpWidget(
        app(
          const Scaffold(
            body: Column(
              children: [
                Expanded(
                  child: HmEmptyView(title: 'A', mood: HmMood.sleep),
                ),
                Expanded(
                  child: HmEmptyView(title: 'B', art: HmArtName.emptyNoAlerts),
                ),
                Expanded(
                  child: HmEmptyView(title: 'C', kind: HmIllustrationKind.book),
                ),
              ],
            ),
          ),
        ),
      );
      final poses = tester
          .widgetList<HmMey>(find.byType(HmMey))
          .map((m) => m.pose)
          .toList();
      expect(poses, [HmPic.meySleep, HmPic.meyBell, HmPic.meyReading]);
    });

    testWidgets('loading shows Mey thinking after 2 seconds', (tester) async {
      await tester.pumpWidget(app(const Scaffold(body: HmLoadingView())));
      expect(find.byType(HmMey), findsNothing);
      await tester.pump(const Duration(milliseconds: 2100));
      expect(find.byKey(const Key('hm-loading-slow')), findsOneWidget);
      expect(tester.widget<HmMey>(find.byType(HmMey)).pose, HmPic.meyThink);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('the Exam Hall shows no mascot', (tester) async {
      await tester.pumpWidget(
        app(
          const Scaffold(
            body: HmPlain(child: HmErrorView(message: 'Saved offline.')),
          ),
        ),
      );
      expect(find.byType(HmMey), findsNothing);
      expect(find.text('Saved offline.'), findsOneWidget);
    });
  });

  group('celebrations', () {
    test('every kind has the mascot mood from the plan table', () {
      expect(HmCelebrationKind.lampLit.mood, HmMood.cheer);
      expect(HmCelebrationKind.lampGold.mood, HmMood.fired);
      expect(HmCelebrationKind.mockFinished.mood, HmMood.cheer);
      expect(HmCelebrationKind.weeklyGoal.mood, HmMood.cheer);
      expect(HmCelebrationKind.referral.mood, HmMood.wow);
      expect(HmCelebrationKind.chest.mood, HmMood.wow);
    });
  });

  group('level up', () {
    for (final scale in [1.0, 2.0]) {
      testWidgets('shows level, title and unlocks at ${scale}x text', (
        tester,
      ) async {
        var closed = 0;
        await tester.pumpWidget(
          app(
            HmLevelUpView(
              level: 4,
              title: 'Lamp Keeper',
              note: 'Keep lighting lamps.',
              unlocked: const ['A new avatar frame'],
              onClose: () => closed++,
              still: true,
            ),
            textScale: scale,
          ),
        );
        expect(tester.takeException(), isNull);
        expect(find.text('Level 4'), findsOneWidget);
        expect(find.text('Lamp Keeper'), findsOneWidget);
        expect(find.text('A new avatar frame'), findsOneWidget);
        expect(tester.widget<HmMey>(find.byType(HmMey)).pose, HmPic.meyFired);
        await tester.ensureVisible(find.byKey(const Key('level-up-continue')));
        await tester.tap(find.byKey(const Key('level-up-continue')));
        expect(closed, 1);
      });
    }

    testWidgets('reduce motion: no confetti, still shown', (tester) async {
      await tester.pumpWidget(
        app(
          const HmLevelUpView(level: 2, title: 'Starter'),
          reduceMotion: true,
        ),
      );
      expect(find.byType(HmConfetti), findsNothing);
      expect(find.text('Level 2'), findsOneWidget);
    });

    testWidgets('Calm Mode skips the screen', (tester) async {
      late bool shown;
      await tester.pumpWidget(
        app(
          Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async => shown = await HmLevelUp.show(
                  context,
                  level: 3,
                  title: 'Reader',
                ),
                child: const Text('go'),
              ),
            ),
          ),
          calm: true,
        ),
      );
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
      expect(shown, isFalse);
      expect(find.byKey(const Key('level-up-screen')), findsNothing);
    });

    testWidgets('opens full screen and closes with Keep going', (tester) async {
      await tester.pumpWidget(
        app(
          Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () =>
                    HmLevelUp.show(context, level: 3, title: 'Reader'),
                child: const Text('go'),
              ),
            ),
          ),
          lite: true,
        ),
      );
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('level-up-screen')), findsOneWidget);
      await tester.tap(find.byKey(const Key('level-up-continue')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('level-up-screen')), findsNothing);
    });
  });
}
