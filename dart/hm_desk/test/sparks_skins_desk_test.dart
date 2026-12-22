// Desk: "Sparks and skins" catalogue and Sparks tabs.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_desk/hm_desk.dart';
import 'package:material_ui/material_ui.dart';

Map<String, dynamic> row(String key, {bool active = true}) => {
  'key': key,
  'kind': 'frame',
  'name': 'Frame $key',
  'description': '',
  'rarity': 'rare',
  'unlockRule': 'points',
  'pricePoints': 150,
  'priceSparks': null,
  'minLevel': null,
  'trophyCode': null,
  'seasonTag': null,
  'collection': null,
  'artworkUrl': null,
  'palette': ['#112233', '#445566'],
  'sortOrder': 1,
  'active': active,
  'owners': 2,
};

Future<(List<Map<String, Object?>>, List<CosmeticQuery>)> pump(
  WidgetTester t,
  List<String> roles,
) async {
  t.view.physicalSize = const Size(1400, 1800);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  final saved = <Map<String, Object?>>[];
  final queries = <CosmeticQuery>[];
  await t.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        sparksSkinsApiProvider.overrideWithValue((
          list: (q) async {
            queries.add(q);
            return {
              'items': [row('a'), row('b', active: false)],
              'total': 51,
              'page': q.page,
              'pageSize': 25,
            };
          },
          save: (i) async {
            saved.add(i);
            return {};
          },
          overview: () async => {
            'sold': 100,
            'spent': 40,
            'reversed': 0,
            'outstanding': 60,
            'holders': 1,
            'last30Days': {'sold': 100, 'spent': 40},
            'topItems': [
              {'key': 'a', 'name': 'Frame a', 'sparksSpent': 40, 'buyers': 1},
            ],
          },
          ledger: ({userId, email}) async => {
            'userId': 'u',
            'nickname': 'Meena',
            'balance': 60,
            'entries': [
              {
                'id': '1',
                'delta': 100,
                'source': 'purchase',
                'reference': 'pay_1',
                'at': '2026-12-01T00:00:00.000Z',
              },
            ],
          },
          products: () async => {
            'items': [
              {
                'id': 'sparks_100',
                'kind': 'sparks',
                'title': '100 Sparks',
                'sparks': 100,
                'pricePaise': 2900,
                'active': true,
              },
            ],
          },
          upload: (key, bytes, name) async =>
              'https://res.cloudinary.com/x/a.png',
        )),
      ],
      child: MaterialApp(
        theme: HmTheme.dark(),
        home: Scaffold(body: SparksSkinsScreen(roles: roles)),
      ),
    ),
  );
  await t.pumpAndSettle();
  return (saved, queries);
}

void main() {
  testWidgets('Ops sees the catalogue, pages it and hides an item', (t) async {
    final (saved, queries) = await pump(t, ['OPS']);
    expect(find.byKey(const Key('cosmetic-a')), findsOneWidget);
    expect(find.text('Page 1 of 3 · 51 items'), findsOneWidget);
    expect(find.byKey(const Key('sparks-skins-tabs')), findsNothing);
    await t.tap(find.byKey(const Key('cosmetic-next')));
    await t.pumpAndSettle();
    expect(queries.last.page, 2);
    await t.tap(find.byKey(const Key('cosmetic-active-a')));
    await t.pumpAndSettle();
    expect(saved.single['key'], 'a');
    expect(saved.single['active'], false);
  });

  testWidgets('Finance sees Sparks totals and packs, read-only', (t) async {
    await pump(t, ['FINANCE']);
    expect(find.byKey(const Key('cosmetic-add')), findsNothing);
    expect(find.byKey(const Key('pack-sparks_100')), findsOneWidget);
    expect(find.text('Frame a'), findsOneWidget);
  });

  testWidgets('Support can look up a ledger but sees no packs', (t) async {
    await pump(t, ['SUPPORT_AGENT']);
    expect(find.byKey(const Key('pack-sparks_100')), findsNothing);
    await t.enterText(find.byKey(const Key('sparks-who')), 'meena@example.com');
    await t.tap(find.byKey(const Key('sparks-lookup')));
    await t.pumpAndSettle();
    expect(find.text('Meena · balance 60 Sparks'), findsOneWidget);
  });

  testWidgets('a role without access sees a plain message', (t) async {
    await pump(t, ['MODERATOR']);
    expect(
      find.textContaining('Your role cannot open this page'),
      findsOneWidget,
    );
  });

  testWidgets('adding a free item saves with no price', (t) async {
    final (saved, _) = await pump(t, ['OPS']);
    await t.tap(find.byKey(const Key('cosmetic-add')));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('cosmetic-key')), 'frame_new');
    await t.enterText(find.byKey(const Key('cosmetic-name')), 'New frame');
    await t.enterText(
      find.byKey(const Key('cosmetic-palette')),
      '#112233, #445566',
    );
    await t.tap(find.byKey(const Key('cosmetic-save')));
    await t.pumpAndSettle();
    expect(saved.single['unlockRule'], 'free');
    expect(saved.single['pricePoints'], isNull);
  });
}
