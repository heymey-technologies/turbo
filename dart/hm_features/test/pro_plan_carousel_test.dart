import 'package:flutter_test/flutter_test.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/hm_features.dart';
import 'package:material_ui/material_ui.dart';

ProductView _p(
  String id,
  int paise,
  int days, {
  String kind = 'pro',
  bool recurring = false,
  String description = 'All of Pro.',
}) => ProductView(
  id: id,
  kind: kind,
  title: id,
  description: description,
  pricePaise: paise,
  days: days,
  recurring: recurring,
);

void main() {
  group('bestValuePlan is computed from the prices, never claimed', () {
    test('picks the cheapest month rate that beats paying monthly', () {
      final plans = proPlans([
        _p('m', 14900, 30),
        _p('q', 39900, 90),
        _p('y', 99900, 365),
      ]);
      expect(bestValuePlan(plans)?.key, 'd365');
    });

    test(
      'marks nothing when a longer plan costs the same or more per month',
      () {
        final plans = proPlans([_p('m', 10000, 30), _p('q', 30000, 90)]);
        expect(bestValuePlan(plans), isNull);
        expect(
          bestValuePlan(proPlans([_p('m', 10000, 30), _p('q', 35000, 90)])),
          isNull,
        );
      },
    );

    test('marks nothing with one plan, no monthly plan, or an Exam Pass', () {
      expect(bestValuePlan(proPlans([_p('m', 10000, 30)])), isNull);
      expect(
        bestValuePlan(proPlans([_p('q', 30000, 90), _p('y', 90000, 365)])),
        isNull,
      );
      expect(
        bestValuePlan(
          proPlans([_p('m', 10000, 30), _p('e', 100, 365, kind: 'exam_pass')]),
        ),
        isNull,
      );
    });
  });

  Widget host(Widget child, {double scale = 1, bool dark = false}) =>
      MaterialApp(
        theme: dark ? HmTheme.dark() : HmTheme.light(),
        home: Builder(
          builder: (c) => MediaQuery(
            data: MediaQuery.of(
              c,
            ).copyWith(textScaler: TextScaler.linear(scale)),
            child: Scaffold(body: SingleChildScrollView(child: child)),
          ),
        ),
      );

  final plans = proPlans([
    _p('m', 14900, 30, description: 'Try Pro for a month.'),
    _p('q', 39900, 90),
    _p('y', 99900, 365),
  ]);

  testWidgets('shows real prices, a computed best value, the catalogue lines '
      'and picks the plan on screen', (tester) async {
    final picked = <String>[];
    await tester.pumpWidget(
      host(
        ProPlanCarousel(
          plans: plans,
          selectedKey: 'd30',
          autoRenew: false,
          features: const ['Desk line one', 'Desk line two'],
          onPick: picked.add,
        ),
      ),
    );
    expect(find.text('₹149'), findsOneWidget);
    expect(find.text('Try Pro for a month.'), findsOneWidget);
    expect(find.text('Desk line one'), findsWidgets);
    expect(find.text('Unlimited daily practice'), findsNothing);
    await tester.tap(find.byKey(const Key('carousel-dot-2')));
    await tester.pumpAndSettle();
    expect(picked.last, 'd365');
    expect(find.text('Best value'), findsOneWidget);
    expect(find.text('₹83 a month'), findsOneWidget);
  });

  testWidgets('with no catalogue lines the default Pro list is used, and no '
      'line is shown as excluded', (tester) async {
    await tester.pumpWidget(
      host(
        ProPlanCarousel(
          plans: plans,
          selectedKey: 'd30',
          autoRenew: false,
          onPick: (_) {},
        ),
      ),
    );
    for (final line in defaultProFeatures.take(2)) {
      expect(find.text(line), findsWidgets);
    }
    expect(find.byIcon(Icons.cancel_outlined), findsNothing);
  });

  testWidgets('an excluded line is drawn only when Desk supplies one', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        ProPlanCarousel(
          plans: plans,
          selectedKey: 'd30',
          autoRenew: false,
          excluded: const ['Something Desk says is missing'],
          onPick: (_) {},
        ),
      ),
    );
    expect(find.byIcon(Icons.cancel_outlined), findsWidgets);
    expect(find.bySemanticsLabel(RegExp('Not included')), findsWidgets);
  });

  testWidgets('the in-card pill buys the real product, and is off by default', (
    tester,
  ) async {
    ProductView? bought;
    await tester.pumpWidget(
      host(
        ProPlanCarousel(
          plans: plans,
          selectedKey: 'd30',
          autoRenew: false,
          onPick: (_) {},
        ),
      ),
    );
    expect(find.byKey(const Key('plan-buy-d30')), findsNothing);
    await tester.pumpWidget(
      host(
        ProPlanCarousel(
          plans: plans,
          selectedKey: 'd30',
          autoRenew: false,
          onPick: (_) {},
          onBuy: (p) => bought = p,
        ),
      ),
    );
    await tester.ensureVisible(find.byKey(const Key('plan-buy-d30')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('plan-buy-d30')));
    expect(bought?.id, 'm');
  });

  for (final scale in [1.0, 2.0]) {
    for (final dark in [false, true]) {
      testWidgets('lays out at ${scale * 100}% text, dark=$dark', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(360, 780);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          host(
            ProPlanCarousel(
              plans: plans,
              selectedKey: 'd90',
              autoRenew: false,
              onPick: (_) {},
              onBuy: (_) {},
            ),
            scale: scale,
            dark: dark,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  }
}
