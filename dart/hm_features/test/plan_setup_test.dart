import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/hm_features.dart';

import 'support/fakes.dart';
import 'support/plan_fakes.dart';

/// Plan setup (BOLT-0018, INT-002-S12, contract PutPlanBody).
void main() {
  Future<void> pumpScreen(
    WidgetTester tester,
    Harness h, {
    VoidCallback? onDone,
  }) async {
    tester.view.physicalSize = const Size(412, 3200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(h.app(PlanSetupScreen(onDone: onDone ?? () {})));
    await tester.pumpAndSettle();
  }

  testWidgets('saves cycles then the plan with an Idempotency-Key', (
    tester,
  ) async {
    final f = PlanFakes();
    final h = f.harness();
    h.container.read(planSetupPendingProvider.notifier).set(true);
    var done = 0;
    await pumpScreen(tester, h, onDone: () => done++);

    await tester.tap(find.byKey(const Key('setup-weekday-90')));
    await tester.tap(find.byKey(const Key('setup-weekend-240')));
    await tester.tap(find.byKey(const Key('setup-pocket-15')));
    await tester.tap(find.byKey(const Key('setup-cycle-tnpsc-group-4-c-2027')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('setup-save')));
    await tester.pumpAndSettle();

    expect(f.setup.calls, [
      'cycles:{tnpsc-group-4: c-2027}',
      'plan:{weekdayMinutes: 90, weekendMinutes: 240, pocketMinutes: 15, balance: 0}:key-1',
    ]);
    expect(done, 1);
    expect(h.container.read(planSetupPendingProvider), isFalse);
  });

  testWidgets('offers up to 15 hours and sends 900 minutes', (tester) async {
    final f = PlanFakes();
    await pumpScreen(tester, f.harness());

    for (final m in [360, 480, 600, 720, 900]) {
      expect(find.byKey(Key('setup-weekday-$m')), findsOneWidget);
      expect(find.byKey(Key('setup-weekend-$m')), findsOneWidget);
    }
    expect(PlanSetupDraft.minutePresets.last, 900);
    expect(find.text('15 h'), findsNWidgets(2));
    expect(find.byKey(const Key('setup-long-day-note')), findsNothing);

    await tester.ensureVisible(find.byKey(const Key('setup-weekend-900')));
    await tester.tap(find.byKey(const Key('setup-weekend-900')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('setup-long-day-note')), findsOneWidget);
    expect(
      find.text(
        'Long days work best with breaks and sleep. Your plan keeps each session short.',
      ),
      findsOneWidget,
    );

    await tester.ensureVisible(find.byKey(const Key('setup-save')));
    await tester.tap(find.byKey(const Key('setup-save')));
    await tester.pumpAndSettle();
    expect(f.setup.calls.last, contains('weekendMinutes: 900'));
  });

  testWidgets('15 h chips wrap on a 320 px phone at 200% text', (tester) async {
    tester.view.physicalSize = const Size(320, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final h = PlanFakes().harness();
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(320, 2400),
          textScaler: TextScaler.linear(2),
        ),
        child: h.app(PlanSetupScreen(onDone: () {})),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('setup-weekday-900')), findsOneWidget);
    final r = tester.getRect(find.byKey(const Key('setup-weekday-900')));
    expect(r.right, lessThanOrEqualTo(320));
    expect(r.height, greaterThanOrEqualTo(48));
  });

  testWidgets('shows the server error code on failure', (tester) async {
    final f = PlanFakes()
      ..setup.saveError = const HmApiException(
        'VALIDATION_FAILED',
        'Choose your main exam first.',
      );
    var done = 0;
    await pumpScreen(tester, f.harness(), onDone: () => done++);
    await tester.tap(find.byKey(const Key('setup-save')));
    await tester.pumpAndSettle();
    expect(
      find.text('Choose your main exam first. (VALIDATION_FAILED)'),
      findsOneWidget,
    );
    expect(done, 0);
  });

  test('balance dial is clamped to -2..2 and labelled', () {
    expect(const PlanSetupDraft().copyWith(balance: 5).balance, 2);
    expect(PlanSetupCopy.balance(2), 'Mostly new topics');
    expect(PlanSetupCopy.minutes(90), '1 h 30 min');
    expect(PlanSetupCopy.minutes(600), '10 h');
    expect(PlanSetupCopy.minutes(900), '15 h');
    expect(PlanSetupDraft.isLongDay(599), isFalse);
    expect(PlanSetupDraft.isLongDay(600), isTrue);
  });

  testWidgets('Today with no plan offers "Set up your plan"', (tester) async {
    final f = PlanFakes()..plan.todayView = sampleToday(hasPlan: false);
    var opened = 0;
    await tester.pumpWidget(
      f.harness().app(
        Scaffold(
          body: TodayTab(
            onOpenStudyMap: () {},
            onStartItem: (_) {},
            onSetUpPlan: () => opened++,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('today-setup-plan')));
    expect(opened, 1);
  });

  group('goldens', () {
    const state = PlanSetupState(
      options: setupOptions,
      draft: PlanSetupDraft(cycles: {'tnpsc-group-4': 'c-2026'}),
    );
    final cases = [
      ('dark', HmTheme.dark(), 1.0, const Size(412, 1800)),
      ('light', HmTheme.light(), 1.0, const Size(412, 1800)),
      ('high_contrast', HmTheme.highContrast(), 1.0, const Size(412, 1800)),
      ('large_text', HmTheme.dark(), 2.0, const Size(360, 3600)),
    ];
    for (final (name, theme, scale, size) in cases) {
      testWidgets('plan setup golden ($name)', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          Harness().app(
            Builder(
              builder: (context) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: TextScaler.linear(scale)),
                child: Scaffold(
                  body: PlanSetupBody(
                    state: state,
                    onEdit: (_) {},
                    onSave: () {},
                  ),
                ),
              ),
            ),
            theme: theme,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await expectLater(
          find.byType(Scaffold),
          matchesGoldenFile('goldens/plan_setup_$name.png'),
        );
      });
    }
  });
}
