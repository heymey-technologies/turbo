import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/hm_features.dart';

import 'support/fakes.dart';
import 'support/plan_fakes.dart';

/// R22: guidance and progressive disclosure. The guided flow, the one-time gate, "See all" on My Plan,
/// and the dead ends that now offer a next step.
void main() {
  Future<void> big(WidgetTester tester, [Size? size]) async {
    tester.view.physicalSize = size ?? const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  group('How HeyMey works', () {
    testWidgets('walks every card in order and ends on Today', (tester) async {
      await big(tester);
      var done = 0;
      await tester.pumpWidget(
        Harness().app(HowItWorksScreen(onDone: () => done++)),
      );
      await tester.pumpAndSettle();

      for (final (i, step) in HowItWorksCopy.steps.indexed) {
        expect(find.text(step.title), findsOneWidget);
        expect(
          find.byKey(const Key('guide-back')),
          i == 0 ? findsNothing : findsOneWidget,
        );
        final last = i == HowItWorksCopy.steps.length - 1;
        expect(find.text(last ? 'Start with Today' : 'Next'), findsOneWidget);
        await tester.tap(find.byKey(const Key('guide-next')));
        await tester.pumpAndSettle();
      }
      expect(done, 1);
    });

    testWidgets('Back returns to the earlier card', (tester) async {
      await big(tester);
      await tester.pumpWidget(Harness().app(const HowItWorksScreen()));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('guide-next')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('guide-back')));
      await tester.pumpAndSettle();
      expect(find.text(HowItWorksCopy.steps.first.title), findsOneWidget);
    });

    testWidgets('Skip is always there and closes it', (tester) async {
      await big(tester);
      var done = 0;
      await tester.pumpWidget(
        Harness().app(HowItWorksScreen(onDone: () => done++)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('guide-skip')));
      expect(done, 1);
    });

    testWidgets('covers the main ideas in plain words', (tester) async {
      final all = HowItWorksCopy.steps
          .map((s) => '${s.title} ${s.body}')
          .join(' ')
          .toLowerCase();
      for (final word in [
        'exam',
        'lamp',
        'recall',
        'practice',
        'mock',
        'readiness',
        'plan',
        'focus',
        'feed',
      ]) {
        expect(all, contains(word), reason: word);
      }
      // No money or urgency talk in a how-to.
      expect(all, isNot(contains('cash')));
      expect(all, isNot(contains('hurry')));
    });

    testWidgets('fits a 320 dp phone at 200% text without overflow', (
      tester,
    ) async {
      await big(tester, const Size(320, 568));
      await tester.pumpWidget(
        Harness().app(
          Builder(
            builder: (c) => MediaQuery(
              data: MediaQuery.of(
                c,
              ).copyWith(textScaler: const TextScaler.linear(2)),
              child: const HowItWorksScreen(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('guide-next')), findsOneWidget);
    });
  });

  group('HowItWorksGate', () {
    testWidgets('opens once on a first visit, and never again', (tester) async {
      await big(tester);
      final h = Harness();
      final kv = h.container.read(secureKeyValueProvider);
      var opened = 0;
      Widget app() => h.app(
        HowItWorksGate(onOpen: () => opened++, child: const Text('Today')),
      );
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      expect(opened, 1);
      // Today's own one-time story is marked seen, because the guide covers it.
      expect(await kv.read('hm-story-today'), isNotNull);

      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      expect(opened, 1);
    });
  });

  group('HmShowMore', () {
    Widget list(int n) => HmShowMore(
      visible: 2,
      children: [for (var i = 0; i < n; i++) Text('row $i')],
    );

    testWidgets('shows the first items and expands on See all', (tester) async {
      await big(tester);
      await tester.pumpWidget(Harness().app(Scaffold(body: list(5))));
      await tester.pumpAndSettle();
      expect(find.text('row 1'), findsOneWidget);
      expect(find.text('row 2'), findsNothing);
      expect(find.text('See all 5'), findsOneWidget);

      await tester.tap(find.byKey(const Key('show-more-toggle')));
      await tester.pumpAndSettle();
      expect(find.text('row 4'), findsOneWidget);
      expect(find.text('Show less'), findsOneWidget);
    });

    testWidgets('has no toggle when everything already fits', (tester) async {
      await big(tester);
      await tester.pumpWidget(Harness().app(Scaffold(body: list(2))));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('show-more-toggle')), findsNothing);
    });
  });

  group('My Plan', () {
    Future<void> pumpPlan(WidgetTester tester, List<PlanDayView> days) async {
      await big(tester);
      await tester.pumpWidget(
        Harness().app(
          Scaffold(
            body: MyPlanBody(days: days, onMark: (_, _) {}, onRebalance: () {}),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    PlanDayView day(int offset, String id) => PlanDayView(
      day: todayDay.add(Duration(days: offset)),
      minutes: 20,
      items: [planItem(id, dayOffset: offset, title: 'Step $id')],
    );

    testWidgets('names one next step and labels it', (tester) async {
      await pumpPlan(tester, sampleDays());
      expect(find.byKey(const Key('plan-next-label')), findsOneWidget);
      expect(find.textContaining('Next: '), findsOneWidget);
    });

    testWidgets('shows today and two more days, the rest behind See all', (
      tester,
    ) async {
      await pumpPlan(tester, [for (var i = 0; i < 10; i++) day(i, 'd$i')]);
      expect(find.text('Step d0'), findsOneWidget);
      expect(find.text('Step d2'), findsOneWidget);
      expect(find.text('Step d3'), findsNothing);
      expect(find.text('See all 9 days'), findsOneWidget);

      await tester.ensureVisible(find.byKey(const Key('show-more-toggle')));
      await tester.tap(find.byKey(const Key('show-more-toggle')));
      await tester.pumpAndSettle();
      expect(find.text('Step d9'), findsOneWidget);
    });
  });

  group('Dead ends', () {
    testWidgets('an empty Exam Alerts list offers a next step', (tester) async {
      await big(tester);
      var opened = 0;
      await tester.pumpWidget(
        Harness().app(
          Scaffold(
            body: ExamAlertsBody(
              items: const [],
              onOpenOfficial: (_) {},
              onOpenSettings: () => opened++,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('alerts-empty-settings')));
      expect(opened, 1);
    });
  });
}
