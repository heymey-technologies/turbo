// Desk Finance: the promo editor. Validation mirrors the API; the preview is worked out from the two prices.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_desk/hm_desk.dart';
import 'package:material_ui/material_ui.dart';

final _now = DateTime(2026, 12, 5, 12);

Map<String, dynamic> _product({
  int price = 12900,
  int? list,
  String? label,
  DateTime? ends,
  bool active = false,
}) => {
  'id': 'pro_1m',
  'title': 'Pro for 1 month',
  'description': 'All of Pro.',
  'pricePaise': price,
  'effectivePricePaise': active ? price : (list ?? price),
  'listPricePaise': list,
  'promoLabel': label,
  'promoEndsAt': ends?.toUtc().toIso8601String(),
  'promoActive': active,
  'active': true,
  'recurring': false,
  'razorpayPlanId': null,
};

void main() {
  group('PromoDraft mirrors the API rules', () {
    PromoDraft d({
      int? list = 12900,
      int? price = 9900,
      String label = '',
      DateTime? ends,
    }) => PromoDraft(
      listPaise: list,
      pricePaise: price,
      label: label,
      endsAt: ends,
    );

    test('percent off comes from the two prices, rounded down', () {
      expect(d(list: 33900, price: 25000).percentOff, 26);
      expect(d(list: 12900, price: 9900).percentOff, 23);
      expect(d(list: 9900, price: 9900).percentOff, isNull);
      expect(d(list: 8000, price: 9900).percentOff, isNull);
      expect(d(list: null).percentOff, isNull);
    });

    test('a good promo is valid, with or without an end time', () {
      expect(d().validate(_now), isNull);
      expect(
        d(ends: _now.add(const Duration(hours: 1))).validate(_now),
        isNull,
      );
    });

    test('the original price must be higher than the promo price', () {
      expect(d(list: 9900, price: 9900).validate(_now), contains('higher'));
      expect(d(list: 8000, price: 9900).validate(_now), contains('higher'));
    });

    test('under 1% off is refused', () {
      expect(d(list: 12900, price: 12899).validate(_now), contains('1%'));
    });

    test(
      'the end time must be in the future, and the instant itself is over',
      () {
        expect(d(ends: _now).validate(_now), contains('future'));
        expect(
          d(ends: _now.subtract(const Duration(minutes: 1))).validate(_now),
          contains('future'),
        );
      },
    );

    test('empty prices, out of range prices and long labels are refused', () {
      expect(d(list: null).validate(_now), contains('original'));
      expect(d(price: null).validate(_now), contains('promo price'));
      expect(d(price: 50).validate(_now), contains('between'));
      expect(d(list: 10000001).validate(_now), contains('between'));
      expect(d(label: 'x' * 31).validate(_now), contains('30'));
    });

    test('rupees parsing', () {
      expect(parseRupees('129'), 12900);
      expect(parseRupees(' 129.5 '), 12950);
      expect(parseRupees('129.50'), 12950);
      expect(parseRupees('12x'), isNull);
      expect(parseRupees('-5'), isNull);
      expect(parseRupees('1.234'), isNull);
      expect(parseRupees(''), isNull);
    });
  });

  group('PromoEditor', () {
    late List<Map<String, Object?>> sets;
    late List<String> ends;

    Future<void> open(
      WidgetTester t,
      Map<String, dynamic> product, {
      double scale = 1,
      Object? setError,
    }) async {
      sets = [];
      ends = [];
      t.view.physicalSize = const Size(1000, 2400);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(
        ProviderScope(
          overrides: [
            promoApiProvider.overrideWithValue((
              set:
                  ({
                    required id,
                    required listPaise,
                    required pricePaise,
                    required confirm,
                    label,
                    endsAt,
                  }) async {
                    if (setError != null) throw setError;
                    sets.add({
                      'id': id,
                      'list': listPaise,
                      'price': pricePaise,
                      'confirm': confirm,
                      'label': label,
                      'endsAt': endsAt,
                    });
                    return {};
                  },
              end: (id) async {
                ends.add(id);
                return {};
              },
            )),
          ],
          child: MaterialApp(
            theme: HmTheme.dark(),
            builder: (c, child) => MediaQuery(
              data: MediaQuery.of(
                c,
              ).copyWith(textScaler: TextScaler.linear(scale)),
              child: child!,
            ),
            home: Builder(
              builder: (context) => Scaffold(
                body: TextButton(
                  onPressed: () => showDialog<bool>(
                    context: context,
                    builder: (_) =>
                        PromoEditor(product: product, clock: () => _now),
                  ),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      );
      await t.tap(find.text('open'));
      await t.pumpAndSettle();
    }

    testWidgets('starts from the stored price as the original price', (
      t,
    ) async {
      await open(t, _product());
      expect(
        t
            .widget<TextField>(find.byKey(const Key('promo-list')))
            .controller!
            .text,
        '129',
      );
      expect(find.text('Fix the form to see the preview.'), findsOneWidget);
      expect(find.byKey(const Key('promo-end')), findsNothing);
      expect(
        t.widget<FilledButton>(find.byKey(const Key('promo-save'))).onPressed,
        isNull,
      );
    });

    testWidgets('live preview shows the percentage and the label as typed', (
      t,
    ) async {
      await open(t, _product());
      await t.enterText(find.byKey(const Key('promo-price')), '99');
      await t.enterText(find.byKey(const Key('promo-label')), 'Launch price');
      await t.pump();
      expect(find.text('23% off'), findsOneWidget);
      expect(find.text('₹99'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('promo-preview')),
          matching: find.text('Launch price'),
        ),
        findsOneWidget,
      );
      expect(find.text('Fix the form to see the preview.'), findsNothing);
    });

    testWidgets('save needs the product code typed back, then sends paise', (
      t,
    ) async {
      await open(t, _product());
      await t.enterText(find.byKey(const Key('promo-price')), '99');
      await t.pump();
      await t.tap(find.byKey(const Key('promo-save')));
      await t.pump();
      expect(find.byKey(const Key('promo-error')), findsOneWidget);
      expect(sets, isEmpty);
      await t.enterText(find.byKey(const Key('promo-confirm')), 'pro_1m');
      await t.tap(find.byKey(const Key('promo-save')));
      await t.pumpAndSettle();
      expect(sets, [
        {
          'id': 'pro_1m',
          'list': 12900,
          'price': 9900,
          'confirm': 'pro_1m',
          'label': null,
          'endsAt': null,
        },
      ]);
      expect(find.byType(PromoEditor), findsNothing);
    });

    testWidgets('an invalid form cannot be saved', (t) async {
      await open(t, _product());
      await t.enterText(find.byKey(const Key('promo-price')), '129');
      await t.pump();
      expect(
        t.widget<FilledButton>(find.byKey(const Key('promo-save'))).onPressed,
        isNull,
      );
    });

    testWidgets('a running promo can be ended in one click', (t) async {
      await open(
        t,
        _product(
          price: 9900,
          list: 12900,
          label: 'Launch price',
          ends: _now.add(const Duration(days: 2)),
          active: true,
        ),
      );
      expect(find.textContaining('Ends '), findsWidgets);
      await t.tap(find.byKey(const Key('promo-end')));
      await t.pumpAndSettle();
      expect(ends, ['pro_1m']);
      expect(find.byType(PromoEditor), findsNothing);
    });

    testWidgets(
      'a server refusal is shown in plain words and the dialog stays',
      (t) async {
        await open(
          t,
          _product(),
          setError: const HmApiException(
            'VALIDATION_FAILED',
            'End time must be in the future.',
            statusCode: 400,
          ),
        );
        await t.enterText(find.byKey(const Key('promo-price')), '99');
        await t.enterText(find.byKey(const Key('promo-confirm')), 'pro_1m');
        await t.pump();
        await t.tap(find.byKey(const Key('promo-save')));
        await t.pumpAndSettle();
        expect(find.text('End time must be in the future.'), findsOneWidget);
        expect(find.byType(PromoEditor), findsOneWidget);
      },
    );

    testWidgets('clearing the end time removes the Ends line', (t) async {
      await open(
        t,
        _product(
          price: 9900,
          list: 12900,
          ends: _now.add(const Duration(days: 2)),
          active: true,
        ),
      );
      expect(find.byKey(const Key('promo-clear-end')), findsOneWidget);
      await t.tap(find.byKey(const Key('promo-clear-end')));
      await t.pump();
      expect(find.text('No end time'), findsWidgets);
      expect(find.byKey(const Key('promo-clear-end')), findsNothing);
    });

    testWidgets('fits at 200% text', (t) async {
      await open(t, _product(price: 9900, list: 12900, active: true), scale: 2);
      expect(t.takeException(), isNull);
    });
  });
}
