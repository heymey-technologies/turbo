import 'package:material_ui/material_ui.dart';
import 'package:hm_design/hm_design.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_features/hm_features.dart';

import 'support/fakes.dart';

/// Plan v2 section 5: daily chest, weekly goals and the trophy shelf. Everything comes from the
/// server or the user's own plan; nothing is invented.
void main() {
  const odds = [
    ChestPrizeView(points: 5, chancePercent: 50),
    ChestPrizeView(points: 10, chancePercent: 30),
    ChestPrizeView(points: 20, chancePercent: 15),
    ChestPrizeView(points: 50, chancePercent: 5),
  ];
  ChestView chest(ChestStatus s, {int? won}) =>
      ChestView(day: '2026-11-30', status: s, rewardPoints: won, odds: odds);

  group('daily chest', () {
    testWidgets('takes no space until the server says it is ready', (
      tester,
    ) async {
      final h = Harness(
        extra: [
          chestProvider.overrideWith(
            (ref) async => chest(ChestStatus.studyFirst),
          ),
        ],
      );
      await tester.pumpWidget(h.app(const Scaffold(body: ChestCard())));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('today-chest')), findsNothing);
      expect(find.byKey(const Key('today-chest-opened')), findsNothing);
    });

    testWidgets('shows the odds, opens once and shows the prize', (
      tester,
    ) async {
      var opens = 0;
      final h = Harness(
        extra: [
          chestProvider.overrideWith((ref) async => chest(ChestStatus.ready)),
          chestOpenerProvider.overrideWithValue(() async {
            opens++;
            return chest(ChestStatus.opened, won: 20);
          }),
        ],
      );
      await tester.pumpWidget(
        h.app(const Scaffold(body: SingleChildScrollView(child: ChestCard()))),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('today-chest-open')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('chest-odds')), findsOneWidget);
      expect(find.text('50 Points'), findsOneWidget);
      expect(find.text('5%'), findsOneWidget);
      expect(find.text('Points only. Never money or Sparks.'), findsOneWidget);
      expect(find.text('Not now'), findsOneWidget);
      await tester.tap(find.byKey(const Key('chest-open')));
      await tester.pumpAndSettle();
      expect(opens, 1);
      expect(find.text('+20 Points!'), findsOneWidget);
      expect(find.byKey(const Key('chest-open')), findsNothing);
      await tester.tap(find.byKey(const Key('chest-done')));
      await tester.pumpAndSettle();
      expect(find.byType(ChestSheet), findsNothing);
    });

    testWidgets('an opened chest is a short note with the real prize', (
      tester,
    ) async {
      final h = Harness(
        extra: [
          chestProvider.overrideWith(
            (ref) async => chest(ChestStatus.opened, won: 10),
          ),
        ],
      );
      await tester.pumpWidget(h.app(const Scaffold(body: ChestCard())));
      await tester.pumpAndSettle();
      expect(
        find.text('Chest opened: +10 Points. A new one tomorrow.'),
        findsOneWidget,
      );
    });

    test('ChestView reads the contract JSON', () {
      final v = ChestView.fromJson({
        'day': '2026-11-30',
        'status': 'study_first',
        'rewardPoints': null,
        'odds': [
          {'points': 5, 'chancePercent': 2.5},
        ],
      });
      expect(v.status, ChestStatus.studyFirst);
      expect(v.odds.single.chanceLabel, '2.5%');
    });
  });

  group('weekly goals', () {
    PlanItemView item(int day, PlanItemStatusView s, {int minutes = 20}) =>
        PlanItemView(
          id: 'i$day${s.name}$minutes',
          day: DateTime.utc(2026, 11, day),
          kind: PlanItemKindView.lesson,
          examCode: 'tnpsc-group-4',
          title: 'Topic',
          minutes: minutes,
          status: s,
        );
    PlanDayView day(int d, List<PlanItemView> items) => PlanDayView(
      day: DateTime.utc(2026, 11, d),
      minutes: items.fold(0, (s, i) => s + i.minutes),
      items: items,
    );

    test('sized from the plan; only done steps count; skips ignored', () {
      final g = weeklyGoals([
        day(23, [
          item(23, PlanItemStatusView.done),
          item(23, PlanItemStatusView.skipped),
        ]),
        day(24, [item(24, PlanItemStatusView.pending, minutes: 30)]),
        day(25, [item(25, PlanItemStatusView.done, minutes: 10)]),
      ]);
      expect(
        [for (final x in g) (x.id, x.done, x.target)],
        [('steps', 2, 3), ('days', 2, 3), ('minutes', 30, 60)],
      );
      expect(g.any((x) => x.met), isFalse);
    });

    test('nothing planned means no goals at all', () {
      expect(weeklyGoals([day(23, const [])]), isEmpty);
    });

    test('the week starts on Monday', () {
      expect(
        weekStartOf(DateTime.utc(2026, 11, 30)),
        DateTime.utc(2026, 11, 30),
      );
      expect(
        weekStartOf(DateTime.utc(2026, 12, 6)),
        DateTime.utc(2026, 11, 30),
      );
    });

    for (final scale in [1.0, 2.0]) {
      testWidgets('card fits at ${scale}x text', (tester) async {
        final goals = weeklyGoals([
          day(23, [item(23, PlanItemStatusView.done)]),
          day(24, [item(24, PlanItemStatusView.done)]),
        ]);
        await tester.pumpWidget(
          MaterialApp(
            theme: HmTheme.light(),
            home: MediaQuery(
              data: MediaQueryData(
                size: const Size(390, 844),
                textScaler: TextScaler.linear(scale),
              ),
              child: Scaffold(
                body: SingleChildScrollView(
                  child: WeeklyGoalsView(goals: goals),
                ),
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
        expect(find.text('All three goals met. Well done.'), findsOneWidget);
        expect(find.byKey(const Key('weekly-goal-steps')), findsOneWidget);
      });
    }
  });

  group('trophy shelf', () {
    testWidgets('earned badges and the ones still to earn', (tester) async {
      final h = Harness(
        extra: [
          myProgressProvider.overrideWith(
            (ref) async => ProgressView(
              xp: 10,
              level: 1,
              levelStartXp: 0,
              nextLevelXp: 100,
              points: 0,
              checkedInToday: false,
              trophies: [
                TrophyView(
                  code: 'first_mock',
                  title: 'First mock finished',
                  earnedAt: DateTime.utc(2026, 11, 25),
                ),
              ],
            ),
          ),
        ],
      );
      await tester.pumpWidget(
        h.app(
          const Scaffold(body: SingleChildScrollView(child: TrophiesSection())),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('1 of ${trophyShelf.length}'), findsOneWidget);
      expect(find.byKey(const Key('trophy-first_mock')), findsOneWidget);
      expect(find.text('Pass a Lit check'), findsOneWidget);
      expect(find.text('Finish an Exam Hall mock'), findsNothing);
    });
  });
}
