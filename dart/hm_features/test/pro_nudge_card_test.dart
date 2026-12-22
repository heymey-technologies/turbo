import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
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

MyLimitsView _limits({bool practiceReached = false}) => MyLimitsView.fromJson({
  'pro': false,
  'level': 3,
  'levelGate': 10,
  'limits': [
    {
      'feature': 'practice',
      'limit': 30,
      'used': practiceReached ? 30 : 4,
      'period': 'day',
      'reached': practiceReached,
      'proFeature': true,
    },
  ],
});

MeInfo _me({
  bool minor = false,
  bool calm = false,
  Duration age = const Duration(days: 20),
}) => MeInfo(
  id: 'u-1',
  email: 'priya@example.com',
  calmMode: calm,
  roles: const ['ASPIRANT'],
  isMinor: minor,
  createdAt: fixedNow.subtract(age),
);

void main() {
  plansTests();
  late List<String> opened;

  setUp(() => opened = []);

  Map<String, String> store(Harness h) =>
      (h.container.read(secureKeyValueProvider) as MemoryKeyValue).values;

  Future<Harness> pump(
    WidgetTester tester, {
    bool flag = true,
    String plan = 'free',
    MeInfo? me,
    int lamps = 3,
    bool practiceReached = false,
    double textScale = 1,
    Map<String, String> seed = const {},
    List<Override> extra = const [],
  }) async {
    final profile = FakeProfileRepository()..user = me ?? _me();
    final h = Harness(
      profile: profile,
      extra: [
        proNudgesEnabledProvider.overrideWith((ref) async => flag),
        subscriptionProvider.overrideWith((ref) async => _plan(plan)),
        myLimitsProvider.overrideWith(
          (ref) async => _limits(practiceReached: practiceReached),
        ),
        lampCountsProvider.overrideWith(
          (ref) async => LampCounts(lit: lamps, gold: 0, total: 40),
        ),
        mockTrendStatsProvider.overrideWith(
          (ref) async => const MockTrendStats([]),
        ),
        routeOpenerProvider.overrideWithValue((c, r) => opened.add(r)),
        ...extra,
      ],
    );
    store(h).addAll(seed);
    await tester.pumpWidget(
      h.app(
        MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
          child: const Scaffold(
            body: SingleChildScrollView(child: ProNudgeSlot()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return h;
  }

  testWidgets('shows one honest sentence tied to the lamps just lit', (
    t,
  ) async {
    await pump(t);
    expect(find.byKey(const Key('pro-nudge-card')), findsOneWidget);
    expect(find.text('Three lamps lit'), findsOneWidget);
    expect(find.textContaining('You have lit 3 lamps.'), findsOneWidget);
    expect(find.text('See Pro'), findsOneWidget);
    expect(find.text('Not now'), findsOneWidget);
    expect(find.textContaining('₹'), findsNothing);
  });

  testWidgets('a limit the learner just hit is the sentence shown', (t) async {
    await pump(t, practiceReached: true);
    expect(find.text("That was today's free practice"), findsOneWidget);
    expect(find.textContaining('all 30 free questions'), findsOneWidget);
  });

  testWidgets('Not now is one tap, is remembered, and the card goes', (
    t,
  ) async {
    final h = await pump(t);
    await t.tap(find.byKey(const Key('pro-nudge-not-now')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('pro-nudge-card')), findsNothing);
    expect(store(h)['hm.pro_nudge.v1'], contains('lastDismissedAt'));
    expect(h.container.read(proNudgeDataProvider).value?.dismissCount, 1);
    expect(opened, isEmpty);
  });

  testWidgets('after Not now nothing returns on the next visit', (t) async {
    final h = await pump(t);
    await t.tap(find.byKey(const Key('pro-nudge-not-now')));
    await t.pumpAndSettle();
    final saved = Map.of(store(h));
    await t.pumpWidget(const SizedBox());
    await pump(t, lamps: 5, seed: saved);
    expect(find.byKey(const Key('pro-nudge-card')), findsNothing);
  });

  testWidgets('the same day shows only one nudge', (t) async {
    final h = await pump(t);
    expect(find.byKey(const Key('pro-nudge-card')), findsOneWidget);
    final saved = Map.of(store(h));
    await t.pumpWidget(const SizedBox());
    await pump(t, seed: saved);
    expect(find.byKey(const Key('pro-nudge-card')), findsNothing);
  });

  testWidgets('See Pro opens the Pro screen and keeps no pressure', (t) async {
    await pump(t);
    await t.tap(find.byKey(const Key('pro-nudge-see-pro')));
    await t.pump();
    expect(opened, ['/store']);
    expect(find.byKey(const Key('pro-nudge-card')), findsNothing);
  });

  testWidgets('Pro learners see nothing', (t) async {
    await pump(t, plan: 'pro');
    expect(find.byKey(const Key('pro-nudge-card')), findsNothing);
    expect(find.byKey(const Key('pro-today-tile')), findsNothing);
  });

  testWidgets('an under-18 account sees nothing', (t) async {
    await pump(t, me: _me(minor: true));
    expect(find.byKey(const Key('pro-nudge-card')), findsNothing);
    expect(find.byKey(const Key('pro-today-tile')), findsNothing);
  });

  testWidgets('nothing in the first 7 days after install', (t) async {
    await pump(t, me: _me(age: const Duration(days: 3)));
    expect(find.byKey(const Key('pro-nudge-card')), findsNothing);
  });

  testWidgets('nothing in Calm Mode', (t) async {
    await pump(t, me: _me(calm: true));
    expect(find.byKey(const Key('pro-nudge-card')), findsNothing);
  });

  testWidgets('nothing while a game or focus screen is active', (t) async {
    await pump(t, extra: [gameActiveProvider.overrideWith(() => _Active())]);
    expect(find.byKey(const Key('pro-nudge-card')), findsNothing);
  });

  testWidgets('nothing when no moment is earned', (t) async {
    await pump(t, lamps: 1);
    expect(find.byKey(const Key('pro-nudge-card')), findsNothing);
  });

  testWidgets('flag off keeps the older quiet tile and no nudge', (t) async {
    await pump(t, flag: false);
    expect(find.byKey(const Key('pro-nudge-card')), findsNothing);
    expect(find.byKey(const Key('pro-today-tile')), findsOneWidget);
  });

  testWidgets('study days are counted once a day on this phone', (t) async {
    final h = await pump(t, lamps: 0);
    final saved = Map.of(store(h));
    await t.pumpWidget(const SizedBox());
    final h2 = await pump(t, lamps: 0, seed: saved);
    expect(h2.container.read(proNudgeDataProvider).value?.days, hasLength(1));
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('fits at ${(scale * 100).round()}% text with 48 dp buttons', (
      t,
    ) async {
      t.view.physicalSize = const Size(360, 780);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await pump(t, textScale: scale);
      expect(t.takeException(), isNull);
      for (final k in ['pro-nudge-not-now', 'pro-nudge-see-pro']) {
        final size = t.getSize(find.byKey(Key(k)));
        expect(size.height, greaterThanOrEqualTo(48), reason: k);
      }
    });
  }
}

ProductView _prod(String id, int days, int paise) => ProductView.fromJson({
  'id': id,
  'kind': 'pro',
  'title': id,
  'description': '',
  'pricePaise': paise,
  'days': days,
  'recurring': false,
});

void plansTests() {
  final plans = proPlans([_prod('m1', 30, 12900), _prod('m3', 90, 29900)]);

  Future<Harness> pumpWidget(
    WidgetTester t,
    Widget child, {
    bool flag = true,
    MeInfo? me,
  }) async {
    final h = Harness(
      profile: FakeProfileRepository()..user = me ?? _me(),
      extra: [proNudgesEnabledProvider.overrideWith((ref) async => flag)],
    );
    await t.pumpWidget(h.app(Scaffold(body: child)));
    await t.pumpAndSettle();
    return h;
  }

  group('plan screen', () {
    testWidgets('the value line shows the real monthly price', (t) async {
      await pumpWidget(t, ProValueLine(plans: plans));
      expect(
        find.textContaining('All Pro features for ₹129 a month.'),
        findsOneWidget,
      );
    });
    testWidgets('the value line is off with the flag and for under-18', (
      t,
    ) async {
      await pumpWidget(t, ProValueLine(plans: plans), flag: false);
      expect(find.byKey(const Key('pro-value-line')), findsNothing);
      await t.pumpWidget(const SizedBox());
      await pumpWidget(t, ProValueLine(plans: plans), me: _me(minor: true));
      expect(find.byKey(const Key('pro-value-line')), findsNothing);
    });
    for (final keep in [false, true]) {
      testWidgets('the downsell step ${keep ? 'keeps' : 'switches'}', (
        t,
      ) async {
        bool? result = false;
        await pumpWidget(
          t,
          Consumer(
            builder: (context, ref, _) => TextButton(
              key: const Key('go'),
              onPressed: () async => result = await showDownsellStep(
                context,
                ref,
                findDownsell(plans, monthlyPlan(plans)!)!,
              ),
              child: const Text('go'),
            ),
          ),
        );
        await t.tap(find.byKey(const Key('go')));
        await t.pumpAndSettle();
        expect(find.text('Before you pay'), findsOneWidget);
        expect(
          find.text('The 3-month plan costs ₹100 a month. You save ₹88.'),
          findsOneWidget,
        );
        await t.tap(
          find.byKey(Key(keep ? 'pro-downsell-keep' : 'pro-downsell-switch')),
        );
        await t.pumpAndSettle();
        expect(result, !keep);
      });
    }
  });
}

class _Active extends GameActive {
  @override
  bool build() => true;
}
