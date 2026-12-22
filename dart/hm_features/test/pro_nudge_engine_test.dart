import 'package:flutter_test/flutter_test.dart';
import 'package:hm_features/hm_features.dart';

ProductView _p(
  String id,
  int days,
  int paise, {
  String kind = 'pro',
  bool recurring = false,
}) => ProductView.fromJson({
  'id': id,
  'kind': kind,
  'title': id,
  'description': '',
  'pricePaise': paise,
  'days': days,
  'recurring': recurring,
});

void main() {
  final now = DateTime.utc(2026, 12, 8, 6); // 11:30 IST
  final installed = now.subtract(const Duration(days: 20));

  const ctx = NudgeContext(
    flagOn: true,
    isPro: false,
    isMinor: false,
    isGuest: false,
    calmMode: false,
    inQuietActivity: false,
  );
  NudgeContext c({
    bool flagOn = true,
    bool isPro = false,
    bool isMinor = false,
    bool isGuest = false,
    bool calm = false,
    bool quiet = false,
  }) => NudgeContext(
    flagOn: flagOn,
    isPro: isPro,
    isMinor: isMinor,
    isGuest: isGuest,
    calmMode: calm,
    inQuietActivity: quiet,
  );
  NudgeHistory h({
    DateTime? install,
    DateTime? shown,
    DateTime? dismissed,
    int count = 0,
    Set<EarnedTrigger> done = const {},
  }) => NudgeHistory(
    installedAt: install ?? installed,
    lastShownAt: shown,
    lastDismissedAt: dismissed,
    dismissCount: count,
    shown: done,
  );
  const lamps3 = EarnedSignals(lampsLit: 3);

  EarnedMoment? pick(
    EarnedSignals s, {
    NudgeContext? ctx0,
    NudgeHistory? hist,
    DateTime? at,
  }) => pickEarnedMoment(
    ctx: ctx0 ?? ctx,
    signals: s,
    history: hist ?? h(),
    now: at ?? now,
  );

  group('who may see a nudge', () {
    test('a free adult with an earned moment sees one', () {
      expect(pick(lamps3)?.trigger, EarnedTrigger.lamp3);
    });
    test('never when the Desk flag is off', () {
      expect(pick(lamps3, ctx0: c(flagOn: false)), isNull);
    });
    test('never for Pro, guests or under-18 accounts', () {
      expect(pick(lamps3, ctx0: c(isPro: true)), isNull);
      expect(pick(lamps3, ctx0: c(isGuest: true)), isNull);
      expect(pick(lamps3, ctx0: c(isMinor: true)), isNull);
    });
    test('never in Calm Mode or during a focus session, mock or check', () {
      expect(pick(lamps3, ctx0: c(calm: true)), isNull);
      expect(pick(lamps3, ctx0: c(quiet: true)), isNull);
    });
  });

  group('hard caps', () {
    test('none in the first 7 days after install', () {
      final fresh = now.subtract(const Duration(days: 6));
      expect(pick(lamps3, hist: h(install: fresh)), isNull);
      final week = now.subtract(const Duration(days: 7));
      expect(pick(lamps3, hist: h(install: week)), isNotNull);
    });
    test('an unknown install date means no nudge', () {
      expect(pick(lamps3, hist: const NudgeHistory()), isNull);
    });
    test('at most one a day, by India day', () {
      // 18:00 UTC is 23:30 IST the same day; 19:00 UTC is already the next IST day.
      final shown = DateTime.utc(2026, 12, 8, 1);
      expect(pick(lamps3, hist: h(shown: shown)), isNull);
      expect(
        pick(
          lamps3,
          hist: h(shown: shown),
          at: DateTime.utc(2026, 12, 8, 19),
        ),
        isNotNull,
      );
    });
    test('quiet for 3 days after Not now', () {
      final d = now.subtract(const Duration(days: 2, hours: 23));
      expect(pick(lamps3, hist: h(dismissed: d, count: 1)), isNull);
      final ok = now.subtract(const Duration(days: 3));
      expect(pick(lamps3, hist: h(dismissed: ok, count: 1)), isNotNull);
    });
    test('three dismissals stop nudges for 30 days', () {
      final d = now.subtract(const Duration(days: 29));
      expect(pick(lamps3, hist: h(dismissed: d, count: 3)), isNull);
      final done = now.subtract(const Duration(days: 30));
      expect(pick(lamps3, hist: h(dismissed: done, count: 3)), isNotNull);
    });
    test('a finished pause starts the count again', () {
      final old = now.subtract(const Duration(days: 31));
      expect(nextDismissCount(h(dismissed: old, count: 3), now), 1);
      expect(nextDismissCount(h(dismissed: old, count: 1), now), 2);
    });
    test('each trigger is shown once, ever', () {
      expect(pick(lamps3, hist: h(done: {EarnedTrigger.lamp3})), isNull);
    });
  });

  group('triggers come only from real behaviour', () {
    test('nothing happened, nothing to say', () {
      expect(pick(const EarnedSignals()), isNull);
    });
    test('five study days, not four', () {
      expect(pick(const EarnedSignals(activeDays: 4)), isNull);
      expect(
        pick(const EarnedSignals(activeDays: 5))?.trigger,
        EarnedTrigger.activeDays,
      );
    });
    test('five lamps replace the three-lamp line', () {
      expect(
        pick(const EarnedSignals(lampsLit: 5))?.trigger,
        EarnedTrigger.lamp5,
      );
      expect(
        earnedTriggers(const EarnedSignals(lampsLit: 5), h()),
        isNot(contains(EarnedTrigger.lamp3)),
      );
    });
    test('a limit just met beats a milestone', () {
      final m = pick(
        const EarnedSignals(
          lampsLit: 5,
          activeDays: 9,
          reachedLimits: {'practice'},
          practiceCap: 15,
        ),
      );
      expect(m?.trigger, EarnedTrigger.practiceCap);
      expect(m?.line, contains('15 free questions'));
    });
    test('mock analysis needs a finished mock and a locked report seen', () {
      expect(
        pick(const EarnedSignals(seenLocked: {EarnedTrigger.mockAnalysis})),
        isNull,
      );
      expect(
        pick(
          const EarnedSignals(
            firstMockDone: true,
            seenLocked: {EarnedTrigger.mockAnalysis},
          ),
        )?.trigger,
        EarnedTrigger.mockAnalysis,
      );
    });
    test('locked things count only when the learner saw them', () {
      for (final t in [
        EarnedTrigger.pyqLocked,
        EarnedTrigger.statsWeeks,
        EarnedTrigger.sundayReport,
      ]) {
        expect(pick(EarnedSignals(seenLocked: {t}))?.trigger, t);
      }
    });
    test('every sentence is short, names no price and no deadline', () {
      for (final t in EarnedTrigger.values) {
        final m = EarnedMomentCopy.build(
          t,
          const EarnedSignals(activeDays: 5, lampsLit: 3, practiceCap: 15),
        );
        expect(m.line.length, lessThan(190), reason: t.name);
        expect(m.line, isNot(contains('₹')), reason: t.name);
        expect(
          m.line.toLowerCase(),
          isNot(
            matches(
              r'last chance|hurry|only today|expires|limited time|fail|waste',
            ),
          ),
          reason: t.name,
        );
      }
    });
  });

  group('plan screen figures come from the catalogue', () {
    final plans = proPlans([
      _p('m1', 30, 12900),
      _p('m3', 90, 29900),
      _p('m12', 365, 89900),
    ]);

    test('the biryani line uses the real monthly price', () {
      final line = proValueLine(plans)!;
      expect(line, startsWith('All Pro features for ₹129 a month.'));
      expect(line, contains('A single chicken biryani costs more.'));
      expect(line, contains('worth more than one biryani a month'));
    });
    test('it follows a price change and is hidden above the comparison', () {
      expect(
        proValueLine(proPlans([_p('m1', 30, 14900)])),
        contains('₹149 a month'),
      );
      expect(proValueLine(proPlans([_p('m1', 30, 15000)])), isNull);
      expect(proValueLine(proPlans([_p('m3', 90, 29900)])), isNull);
    });
    test('the downsell is the next longer plan, with real figures', () {
      final d = findDownsell(plans, monthlyPlan(plans)!)!;
      expect(d.months, 3);
      expect(d.perMonthPaise, 10000);
      expect(d.savedPaise, 12900 * 3 - 29900);
      expect(d.line, 'The 3-month plan costs ₹100 a month. You save ₹88.');
    });
    test('it is skipped when the longer plan is not cheaper per month', () {
      final dear = proPlans([_p('m1', 30, 12900), _p('m3', 90, 40000)]);
      expect(findDownsell(dear, monthlyPlan(dear)!), isNull);
      final same = proPlans([_p('m1', 30, 12900), _p('m3', 90, 38700)]);
      expect(findDownsell(same, monthlyPlan(same)!), isNull);
    });
    test('it jumps over a dearer plan to the next real saving', () {
      final mixed = proPlans([
        _p('m1', 30, 12900),
        _p('m3', 90, 40000),
        _p('m12', 365, 89900),
      ]);
      expect(findDownsell(mixed, monthlyPlan(mixed)!)?.months, 12);
    });
    test('it never shows for a plan that is not the one-month plan', () {
      expect(findDownsell(plans, plans[1]), isNull);
    });
    test('an Exam Pass is never offered as a downsell', () {
      final ep = proPlans([
        _p('m1', 30, 12900),
        _p('ep', 400, 20000, kind: 'exam_pass'),
      ]);
      expect(findDownsell(ep, monthlyPlan(ep)!), isNull);
    });
  });
}
