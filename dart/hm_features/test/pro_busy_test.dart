import 'package:flutter_test/flutter_test.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_features/hm_features.dart';
import 'package:material_ui/material_ui.dart';

import 'support/exam_hall_fakes.dart';
import 'support/fakes.dart';
import 'support/practice_fakes.dart';

/// Opens [screen] on top of a home page, so closing it can be tested too.
Widget _home(Widget Function() screen) => Builder(
  builder: (context) => Scaffold(
    body: TextButton(
      onPressed: () => Navigator.of(
        context,
      ).push(MaterialPageRoute<void>(builder: (_) => screen())),
      child: const Text('open'),
    ),
  ),
);

Future<void> _busyWhileOpen(
  WidgetTester t,
  Harness h,
  Widget Function() screen,
) async {
  await t.pumpWidget(h.app(_home(screen)));
  await t.pumpAndSettle();
  expect(h.container.read(gameActiveProvider), isFalse);
  await t.tap(find.text('open'));
  await t.pump();
  await t.pump(const Duration(milliseconds: 400));
  expect(
    h.container.read(gameActiveProvider),
    isTrue,
    reason: 'the Today nudge and Pro sheets must see busy',
  );
  // Close the route; the flag clears.
  t.state<NavigatorState>(find.byType(Navigator)).pop();
  await t.pumpAndSettle();
  expect(h.container.read(gameActiveProvider), isFalse);
}

void main() {
  testWidgets('Exam Hall marks the study as busy while it is open', (t) async {
    final h = ExamHallFakes().harness();
    await _busyWhileOpen(t, h, () => const ExamHallScreen());
  });

  testWidgets('a Lit check marks the study as busy while it is open', (
    t,
  ) async {
    final h = StudyFakes().harness();
    await _busyWhileOpen(
      t,
      h,
      () => const CheckScreen(
        request: (topicId: 't-1', kind: CheckKind.lit, lessonStep: true),
      ),
    );
  });

  testWidgets('the focus timer marks the study as busy while it runs', (
    t,
  ) async {
    final h = Harness();
    await t.pumpWidget(h.app(const StudyBusyScope(child: SizedBox())));
    await t.pump();
    expect(h.container.read(gameActiveProvider), isTrue);
    await t.pumpWidget(h.app(const SizedBox()));
    await t.pump();
    await t.pump();
    expect(h.container.read(gameActiveProvider), isFalse);
  });

  testWidgets('the Today nudge sees busy and stays away during a mock', (
    t,
  ) async {
    final h = Harness(
      profile: FakeProfileRepository()
        ..user = MeInfo(
          id: 'u-1',
          email: 'priya@example.com',
          calmMode: false,
          roles: const ['ASPIRANT'],
          isMinor: false,
          createdAt: fixedNow.subtract(const Duration(days: 20)),
        ),
      extra: [
        proNudgesEnabledProvider.overrideWith((ref) async => true),
        subscriptionProvider.overrideWith(
          (ref) async => SubscriptionView.fromJson({
            'plan': 'free',
            'proUntil': null,
            'sparks': 0,
            'purchases': <Object>[],
            'autopay': <Object>[],
          }),
        ),
        myLimitsProvider.overrideWith(
          (ref) async => MyLimitsView.fromJson({
            'pro': false,
            'level': 3,
            'levelGate': 10,
            'limits': <Object>[],
          }),
        ),
        mockTrendStatsProvider.overrideWith(
          (ref) async => const MockTrendStats([]),
        ),
        lampCountsProvider.overrideWith(
          (ref) async => const LampCounts(lit: 5, gold: 0, total: 40),
        ),
      ],
    );
    await h.container.read(meProvider.future);
    await h.container.read(subscriptionProvider.future);
    // Without busy the same learner is nudged, so the null below really comes from busy.
    final open = await h.container.read(proNudgeMomentProvider.future);
    expect(open, isNotNull);
    h.container.invalidate(proNudgeMomentProvider);
    h.container.read(gameActiveProvider.notifier).setActive(true);
    final moment = await h.container.read(proNudgeMomentProvider.future);
    expect(moment, isNull);
    h.container.dispose();
    await t.pump(const Duration(milliseconds: 10));
  });
}
