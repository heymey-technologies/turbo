import 'package:flutter_test/flutter_test.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hm_features/hm_features.dart';

FeatureLimitView limit({
  String feature = 'practice',
  int? cap = 15,
  int used = 12,
  String period = 'day',
}) => FeatureLimitView(
  feature: feature,
  limit: cap,
  used: used,
  period: period,
  reached: cap != null && used >= cap,
);

void main() {
  group('limits copy', () {
    test('usage line reads as a plain sentence', () {
      expect(LimitsCopy.usageLine(limit()), '12 of 15 today');
      expect(
        LimitsCopy.usageLine(limit(cap: 1, used: 1, period: 'week')),
        '1 of 1 this week',
      );
      expect(
        LimitsCopy.usageLine(
          limit(feature: 'mistakes', cap: 20, used: 20, period: 'total'),
        ),
        '20 of 20',
      );
    });

    test('no line for Pro or unknown, and never above the cap', () {
      expect(LimitsCopy.usageLine(limit(cap: null)), isNull);
      expect(LimitsCopy.usageLine(null), isNull);
      expect(LimitsCopy.usageLine(limit(used: 40)), '15 of 15 today');
    });

    test('the sheet says when it opens and never uses pressure words', () {
      final day = LimitsCopy.sheetBody(limit());
      expect(day, contains('tomorrow at 12 AM'));
      expect(day, contains('Pro removes the limit'));
      expect(LimitsCopy.sheetBody(limit(period: 'week')), contains('Monday'));
      for (final l in [
        limit(),
        limit(period: 'week'),
        limit(period: 'total', feature: 'mistakes'),
      ]) {
        final all = '${LimitsCopy.sheetTitle(l)} ${LimitsCopy.sheetBody(l)}'
            .toLowerCase();
        for (final bad in [
          'hurry',
          'last chance',
          'only today',
          'streak',
          'expires',
        ]) {
          expect(all, isNot(contains(bad)));
        }
      }
    });

    test('level gate banner: before and after the gate, nothing for Pro', () {
      final before = LimitsCopy.levelGateBanner(
        pro: false,
        level: 4,
        levelGate: 10,
        practice: limit(cap: 30, used: 2),
      );
      expect(before, contains('Up to level 10'));
      expect(before, contains('30 practice questions a day'));
      final after = LimitsCopy.levelGateBanner(
        pro: false,
        level: 11,
        levelGate: 10,
        practice: limit(),
      );
      expect(after, startsWith('From level 11'));
      expect(
        LimitsCopy.levelGateBanner(
          pro: true,
          level: 11,
          levelGate: 10,
          practice: limit(cap: null),
        ),
        isNull,
      );
      expect(
        LimitsCopy.levelGateBanner(
          pro: false,
          level: 1,
          levelGate: 10,
          practice: null,
        ),
        isNull,
      );
    });
  });

  group('show at most once per IST day, never mid-question', () {
    final noon = DateTime.utc(2026, 12, 4, 6, 30);
    test('first time today shows; same IST day does not; next day does', () {
      expect(shouldShowProSheet(shownOnIstDay: null, now: noon), isTrue);
      expect(
        shouldShowProSheet(shownOnIstDay: '2026-12-04', now: noon),
        isFalse,
      );
      expect(
        shouldShowProSheet(shownOnIstDay: '2026-12-03', now: noon),
        isTrue,
      );
    });
    test('the IST day rolls over at 18:30 UTC', () {
      expect(istDayOf(DateTime.utc(2026, 12, 4, 18, 29)), '2026-12-04');
      expect(istDayOf(DateTime.utc(2026, 12, 4, 18, 30)), '2026-12-05');
    });
    test('mid-question never shows', () {
      expect(
        shouldShowProSheet(shownOnIstDay: null, now: noon, midQuestion: true),
        isFalse,
      );
    });
  });

  test('MyLimitsView reads the server shape', () {
    final v = MyLimitsView.fromJson({
      'pro': false,
      'level': 11,
      'levelGate': 10,
      'limits': [
        {
          'feature': 'practice',
          'limit': 15,
          'used': 3,
          'period': 'day',
          'reached': false,
          'resetsAt': '2026-12-04T18:30:00.000Z',
          'proFeature': true,
        },
        {
          'feature': 'mocks',
          'limit': null,
          'used': 0,
          'period': 'week',
          'reached': false,
          'resetsAt': null,
          'proFeature': true,
        },
      ],
    });
    expect(v.of('practice')!.limit, 15);
    expect(v.of('practice')!.resetsAt, DateTime.utc(2026, 12, 4, 18, 30));
    expect(v.of('mocks')!.limit, isNull);
    expect(v.of('nothing'), isNull);
  });

  group('Pro limit sheet', () {
    Widget host(Widget child) => MaterialApp(
      theme: HmTheme.dark(),
      home: Scaffold(body: child),
    );

    testWidgets('Not now comes first, See Pro second, both work at 200% text', (
      tester,
    ) async {
      var notNow = 0;
      var seePro = 0;
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: host(
            ProLimitSheet(
              limit: limit(),
              onNotNow: () => notNow++,
              onSeePro: () => seePro++,
            ),
          ),
        ),
      );
      final first = tester
          .getTopLeft(find.byKey(const Key('pro-limit-not-now')))
          .dy;
      final second = tester
          .getTopLeft(find.byKey(const Key('pro-limit-see-pro')))
          .dy;
      expect(first, lessThan(second));
      expect(find.text("You've used today's practice."), findsOneWidget);
      await tester.ensureVisible(find.byKey(const Key('pro-limit-not-now')));
      await tester.tap(find.byKey(const Key('pro-limit-not-now')));
      await tester.ensureVisible(find.byKey(const Key('pro-limit-see-pro')));
      await tester.tap(find.byKey(const Key('pro-limit-see-pro')));
      expect([notNow, seePro], [1, 1]);
    });
  });
}
