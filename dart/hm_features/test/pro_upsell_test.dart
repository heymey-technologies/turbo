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

Override _subscription(String plan) =>
    subscriptionProvider.overrideWith((ref) async => _plan(plan));

const _key = 'hm.pro_upsell.shown_at';
const _dismissKey = 'hm.pro_upsell.dismissed_at';

class _Opener extends ConsumerWidget {
  const _Opener({required this.onResult});

  final void Function(bool) onResult;

  @override
  Widget build(BuildContext context, WidgetRef ref) => TextButton(
    key: const Key('open'),
    onPressed: () async => onResult(
      await maybeShowProUpsell(context, ref, ProUpsellMoment.lessonDone),
    ),
    child: const Text('open'),
  );
}

void main() {
  group('shouldShowProUpsell', () {
    final now = fixedNow;
    bool ok({
      bool eligible = true,
      bool calm = false,
      bool game = false,
      DateTime? shown,
      DateTime? dismissed,
    }) => shouldShowProUpsell(
      eligible: eligible,
      calmMode: calm,
      inGame: game,
      now: now,
      lastShown: shown,
      lastDismissed: dismissed,
    );

    test('shows for an eligible learner with no history', () {
      expect(ok(), isTrue);
    });
    test('never for Pro, guests or minors (not eligible)', () {
      expect(ok(eligible: false), isFalse);
    });
    test('never in Calm Mode', () => expect(ok(calm: true), isFalse));
    test('never during a game', () => expect(ok(game: true), isFalse));
    test('once per day', () {
      expect(ok(shown: now.subtract(const Duration(hours: 1))), isFalse);
      expect(ok(shown: now.subtract(const Duration(days: 1))), isTrue);
    });
    test('seven quiet days after Not now', () {
      expect(ok(dismissed: now.subtract(const Duration(days: 3))), isFalse);
      expect(ok(dismissed: now.subtract(const Duration(days: 7))), isTrue);
    });
  });

  group('copy', () {
    test('has no price, timer or urgency wording', () {
      final all = [
        for (final m in ProUpsellMoment.values) ...[
          ProUpsellCopy.title(m),
          ProUpsellCopy.body(m),
        ],
        ProUpsellCopy.reassurance,
      ].join(' ').toLowerCase();
      for (final bad in ['₹', 'rs.', 'offer', 'hurry', 'last chance', 'only']) {
        expect(all.contains(bad), isFalse, reason: bad);
      }
    });
  });

  group('sheet', () {
    Future<(Harness, List<bool>)> pump(
      WidgetTester tester, {
      String plan = 'free',
      List<Override> extra = const [],
    }) async {
      final results = <bool>[];
      final h = Harness(extra: [_subscription(plan), ...extra]);
      await tester.pumpWidget(
        h.app(Scaffold(body: _Opener(onResult: results.add))),
      );
      await tester.pumpAndSettle();
      return (h, results);
    }

    testWidgets('shows once for a free learner, Not now first', (tester) async {
      final (h, results) = await pump(tester);
      await tester.tap(find.byKey(const Key('open')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('pro-upsell-sheet')), findsOneWidget);
      final notNow = tester.getTopLeft(
        find.byKey(const Key('pro-upsell-not-now')),
      );
      final seePro = tester.getTopLeft(
        find.byKey(const Key('pro-upsell-see-pro')),
      );
      expect(notNow.dy < seePro.dy, isTrue);
      await tester.tap(find.byKey(const Key('pro-upsell-not-now')));
      await tester.pumpAndSettle();
      expect(results, [true]);
      final kv = h.container.read(secureKeyValueProvider);
      expect(await kv.read(_key), isNotNull);
      expect(await kv.read(_dismissKey), isNotNull);

      await tester.tap(find.byKey(const Key('open')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('pro-upsell-sheet')), findsNothing);
      expect(results, [true, false]);
    });

    testWidgets('does not show for a Pro learner', (tester) async {
      final (_, results) = await pump(tester, plan: 'pro');
      await tester.tap(find.byKey(const Key('open')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('pro-upsell-sheet')), findsNothing);
      expect(results, [false]);
    });

    testWidgets('does not show during a game', (tester) async {
      final (h, results) = await pump(tester);
      h.container.read(gameActiveProvider.notifier).setActive(true);
      await tester.tap(find.byKey(const Key('open')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('pro-upsell-sheet')), findsNothing);
      expect(results, [false]);
    });

    testWidgets('does not show in Calm Mode', (tester) async {
      final profile = FakeProfileRepository()
        ..user = const MeInfo(
          id: 'u-1',
          email: null,
          calmMode: true,
          roles: ['ASPIRANT'],
        );
      final results = <bool>[];
      final h = Harness(extra: [_subscription('free')], profile: profile);
      await tester.pumpWidget(
        h.app(Scaffold(body: _Opener(onResult: results.add))),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('open')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('pro-upsell-sheet')), findsNothing);
      expect(results, [false]);
    });
  });

  group('GameActiveScope', () {
    testWidgets('marks a game open while it is on screen', (tester) async {
      final h = Harness();
      addTearDown(h.container.dispose);
      await tester.pumpWidget(
        h.app(const GameActiveScope(child: Text('game'))),
      );
      await tester.pump();
      expect(h.container.read(gameActiveProvider), isTrue);
      await tester.pumpWidget(h.app(const Text('gone')));
      await tester.pump();
      expect(h.container.read(gameActiveProvider), isFalse);
    });
  });
}
