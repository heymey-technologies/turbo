import 'package:flutter_test/flutter_test.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_features/hm_features.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fakes.dart';

SubscriptionView _plan(String plan) => SubscriptionView.fromJson({
  'plan': plan,
  'proUntil': null,
  'sparks': 0,
  'purchases': <Object>[],
  'autopay': <Object>[],
});

void main() {
  late List<String> opened;
  setUp(() => opened = []);

  Future<Harness> pump(
    WidgetTester t,
    Widget child, {
    bool flag = true,
    String plan = 'free',
    bool minor = false,
    double textScale = 1,
  }) async {
    final h = Harness(
      profile: FakeProfileRepository()
        ..user = MeInfo(
          id: 'u-1',
          email: 'priya@example.com',
          calmMode: false,
          roles: const ['ASPIRANT'],
          isMinor: minor,
          createdAt: fixedNow.subtract(const Duration(days: 20)),
        ),
      extra: [
        proNudgesEnabledProvider.overrideWith((ref) async => flag),
        subscriptionProvider.overrideWith((ref) async => _plan(plan)),
        routeOpenerProvider.overrideWithValue((c, r) => opened.add(r)),
      ],
    );
    await t.pumpWidget(
      h.app(
        MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
          child: Scaffold(body: SingleChildScrollView(child: child)),
        ),
      ),
    );
    await t.pumpAndSettle();
    return h;
  }

  const row = ProInlineRow(
    trigger: EarnedTrigger.sundayReport,
    label: 'Pro adds the trend across weeks to this report.',
  );

  testWidgets(
    'shows a small row, marks the locked part as seen, and opens Pro',
    (t) async {
      final h = await pump(t, row);
      expect(find.byKey(const Key('pro-locked-hint')), findsOneWidget);
      expect(
        find.text('Pro adds the trend across weeks to this report.'),
        findsOneWidget,
      );
      expect(
        h.container.read(proNudgeDataProvider).value?.seen.keys,
        contains(EarnedTrigger.sundayReport),
      );
      await t.tap(find.byKey(const Key('pro-locked-hint')));
      await t.pump();
      expect(opened, ['/store']);
    },
  );

  testWidgets('the mock analysis row records the mock analysis trigger', (
    t,
  ) async {
    final h = await pump(
      t,
      const ProInlineRow(
        trigger: EarnedTrigger.mockAnalysis,
        label: 'Pro adds the section-wise report.',
      ),
    );
    expect(
      h.container.read(proNudgeDataProvider).value?.seen.keys,
      contains(EarnedTrigger.mockAnalysis),
    );
  });

  for (final c in [
    (name: 'flag off', flag: false, plan: 'free', minor: false),
    (name: 'a Pro learner', flag: true, plan: 'pro', minor: false),
    (name: 'an under-18 account', flag: true, plan: 'free', minor: true),
  ]) {
    testWidgets('nothing and nothing recorded for ${c.name}', (t) async {
      final h = await pump(t, row, flag: c.flag, plan: c.plan, minor: c.minor);
      expect(find.byKey(const Key('pro-locked-hint')), findsNothing);
      expect(
        (await h.container.read(proNudgeDataProvider.future)).seen,
        isEmpty,
      );
    });
  }

  testWidgets('keeps a 48 dp target at 200% text', (t) async {
    t.view.physicalSize = const Size(360, 780);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await pump(t, row, textScale: 2);
    expect(t.takeException(), isNull);
    expect(
      t.getSize(find.byKey(const Key('pro-locked-hint'))).height,
      greaterThanOrEqualTo(48),
    );
  });
}
