import 'package:flutter_test/flutter_test.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/hm_features.dart';
import 'package:material_ui/material_ui.dart';

final _now = DateTime.utc(2026, 12, 5, 6);

Map<String, dynamic> _json({
  int price = 9900,
  Map<String, dynamic>? promo,
  String id = 'pro_1m',
  int days = 30,
}) => {
  'id': id,
  'kind': 'pro',
  'title': id,
  'description': 'All of Pro.',
  'pricePaise': price,
  'days': days,
  'recurring': false,
  'promo': promo,
};

Map<String, dynamic> _promo({DateTime? ends, int list = 12900}) => {
  'listPricePaise': list,
  'percentOff': 23,
  'label': 'Launch price',
  'endsAt': ends?.toIso8601String(),
  'listPerMonthPaise': list,
};

ProductView _view(Map<String, dynamic> j, {Duration offset = Duration.zero}) =>
    ProductView.fromJson(j, serverOffset: offset);

void main() {
  late DateTime clock;
  setUp(() {
    clock = _now;
    storeClock = () => clock;
  });
  tearDown(() => storeClock = DateTime.now);

  group('promo model: only what the server sent', () {
    test('no promo object means the price alone', () {
      final p = _view(_json());
      expect(p.promoActive, isFalse);
      expect(p.listPrice, isNull);
      expect(p.price, '₹99');
      expect(p.promoRemaining, isNull);
    });

    test('active promo with an end time in the future', () {
      final p = _view(
        _json(promo: _promo(ends: _now.add(const Duration(hours: 5)))),
      );
      expect(p.promoActive, isTrue);
      expect(p.listPrice, '₹129');
      expect(p.price, '₹99');
      expect(p.percentOff, 23);
      expect(p.promoRemaining, const Duration(hours: 5));
    });

    test('a promo with no end time stays active and has no countdown', () {
      final p = _view(_json(promo: _promo()));
      expect(p.promoActive, isTrue);
      expect(p.promoRemaining, isNull);
    });

    test('when the end time passes on screen the price becomes the list '
        'price, as the server will charge', () {
      final p = _view(
        _json(promo: _promo(ends: _now.add(const Duration(minutes: 1)))),
      );
      expect(p.price, '₹99');
      clock = _now.add(const Duration(minutes: 1));
      expect(p.promoActive, isFalse);
      expect(p.price, '₹129');
      expect(p.listPrice, isNull);
    });

    test('a list price not above the price is never shown as a promo', () {
      final p = _view(_json(promo: _promo(list: 9900)));
      expect(p.promoActive, isFalse);
      expect(p.price, '₹99');
    });

    test('a wrong phone clock cannot extend a promo: server time wins', () {
      final ends = _now.subtract(const Duration(hours: 1));
      final p = _view(
        _json(promo: _promo(ends: ends)),
        offset: const Duration(days: 1),
      );
      expect(p.promoActive, isFalse);
      expect(p.price, '₹129');
    });

    test('catalogue reads serverNow into an offset', () {
      final c = StoreCatalogue.fromJson({
        'items': [
          _json(promo: _promo(ends: _now.add(const Duration(hours: 2)))),
        ],
        'priceNote': '',
        'live': false,
        'serverNow': _now.add(const Duration(hours: 3)).toIso8601String(),
      });
      expect(c.products.single.promoActive, isFalse);
    });

    test('formatters', () {
      expect(
        formatPromoRemaining(const Duration(seconds: 20)),
        'under a minute',
      );
      expect(formatPromoRemaining(const Duration(minutes: 12)), '12 min');
      expect(
        formatPromoRemaining(const Duration(hours: 5, minutes: 2)),
        '5 h 02 min',
      );
      expect(formatPromoEnd(DateTime(2026, 12, 9, 0, 5)), '9 Dec, 12:05 am');
      expect(formatPromoEnd(DateTime(2026, 12, 9, 18, 30)), '9 Dec, 6:30 pm');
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

  Widget price(ProductView p, {VoidCallback? onEnded}) =>
      PromoPrice(product: p, price: Text(p.price), onEnded: onEnded);

  group('PromoPrice', () {
    testWidgets('no promo shows the price and nothing else', (t) async {
      await t.pumpWidget(host(price(_view(_json()))));
      expect(find.text('₹99'), findsOneWidget);
      expect(find.textContaining('% off'), findsNothing);
      expect(find.textContaining('Ends'), findsNothing);
      expect(find.byKey(const Key('list-price-pro_1m')), findsNothing);
    });

    testWidgets('over a day left: struck price, chip, label, end date, no '
        'countdown', (t) async {
      final ends = _now.add(const Duration(days: 4));
      await t.pumpWidget(host(price(_view(_json(promo: _promo(ends: ends))))));
      expect(find.text('₹99'), findsOneWidget);
      final strike = t.widget<Text>(find.byKey(const Key('list-price-pro_1m')));
      expect(strike.data, '₹129');
      expect(strike.style?.decoration, TextDecoration.lineThrough);
      expect(find.text('23% off'), findsOneWidget);
      expect(find.text('Launch price'), findsOneWidget);
      expect(find.byKey(const Key('promo-ends-pro_1m')), findsOneWidget);
      expect(find.textContaining('Ends in'), findsNothing);
    });

    testWidgets('inside the last 24 hours it adds a plain countdown', (
      t,
    ) async {
      final ends = _now.add(const Duration(hours: 5, minutes: 12));
      await t.pumpWidget(host(price(_view(_json(promo: _promo(ends: ends))))));
      expect(find.textContaining('Ends in 5 h 12 min'), findsOneWidget);
      clock = _now.add(const Duration(minutes: 30));
      await t.pump(const Duration(seconds: 30));
      expect(find.textContaining('Ends in 4 h 42 min'), findsOneWidget);
    });

    testWidgets('when the promo ends on screen it drops the offer and asks '
        'for a reload once', (t) async {
      var ended = 0;
      final ends = _now.add(const Duration(seconds: 20));
      await t.pumpWidget(
        host(
          price(
            _view(_json(promo: _promo(ends: ends))),
            onEnded: () => ended++,
          ),
        ),
      );
      expect(find.textContaining('Ends in'), findsOneWidget);
      clock = _now.add(const Duration(minutes: 1));
      await t.pump(const Duration(seconds: 30));
      await t.pump(const Duration(seconds: 30));
      expect(ended, 1);
      expect(find.textContaining('Ends'), findsNothing);
      expect(find.byKey(const Key('list-price-pro_1m')), findsNothing);
    });

    testWidgets('reads as one sentence to a screen reader', (t) async {
      final h = t.ensureSemantics();
      final ends = _now.add(const Duration(hours: 2));
      await t.pumpWidget(host(price(_view(_json(promo: _promo(ends: ends))))));
      expect(
        find.bySemanticsLabel(RegExp('was ₹129, 23 percent off')),
        findsOneWidget,
      );
      h.dispose();
    });

    testWidgets('survives 200% text without overflow', (t) async {
      final ends = _now.add(const Duration(hours: 2));
      final p = _view(_json(promo: _promo(ends: ends)));
      await t.pumpWidget(host(SizedBox(width: 260, child: price(p)), scale: 2));
      expect(t.takeException(), isNull);
    });
  });

  group('plan carousel with a promo', () {
    ProductView mk(
      String id,
      int paise,
      int days, {
      Map<String, dynamic>? promo,
    }) => _view({..._json(price: paise, id: id, days: days), 'promo': promo});

    testWidgets('promo only where the server sent one; same note on every '
        'card; per-month from real prices', (t) async {
      final plans = proPlans([
        mk('m', 12900, 30),
        mk(
          'q',
          25000,
          90,
          promo: _promo(list: 33900, ends: _now.add(const Duration(days: 3))),
        ),
        mk('y', 84900, 365),
      ]);
      await t.pumpWidget(
        host(
          ProPlanCarousel(
            plans: plans,
            selectedKey: 'd90',
            autoRenew: false,
            onPick: (_) {},
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(find.byKey(const Key('list-price-q')), findsOneWidget);
      expect(find.byKey(const Key('list-price-m')), findsNothing);
      expect(find.byKey(const Key('price-d90')), findsOneWidget);
      expect(find.text(priceTodayNote), findsWidgets);
      expect(find.text('₹83 a month'), findsOneWidget);
    });
  });
}
