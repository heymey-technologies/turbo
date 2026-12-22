@Tags(['golden'])
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_desk/hm_desk.dart';
import 'package:material_ui/material_ui.dart';

/// Goldens for Desk "Sparks and skins": catalogue tab (Ops) and Sparks tab (Finance), light and dark, 100% and 200% text.
void main() {
  Map<String, dynamic> row(String k, String kind, String rule) => {
    'key': k,
    'kind': kind,
    'name': 'Sample $k',
    'description': '',
    'rarity': 'rare',
    'unlockRule': rule,
    'pricePoints': rule == 'points' ? 150 : null,
    'priceSparks': rule == 'sparks' ? 40 : null,
    'minLevel': null,
    'trophyCode': null,
    'seasonTag': null,
    'collection': null,
    'artworkUrl': null,
    'palette': ['#2F7D4F', '#9BD3A8'],
    'sortOrder': 1,
    'active': true,
    'owners': 3,
  };
  for (final (tab, roles) in const [
    ('catalogue', ['OPS']),
    ('sparks', ['FINANCE']),
  ]) {
    for (final (name, theme) in [
      ('light', HmTheme.light()),
      ('dark', HmTheme.dark()),
    ]) {
      for (final (scale, suffix) in const [(1.0, ''), (2.0, '_200')]) {
        testWidgets('desk $tab golden ($name$suffix)', (tester) async {
          tester.view.physicalSize = Size(
            scale > 1 ? 900 : 1200,
            scale > 1 ? 3600 : 1700,
          );
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            ProviderScope(
              retry: (_, _) => null,
              overrides: [
                sparksSkinsApiProvider.overrideWithValue((
                  list: (q) async => {
                    'items': [
                      row('a', 'frame', 'points'),
                      row('b', 'theme', 'sparks'),
                      row('c', 'skin', 'free'),
                    ],
                    'total': 3,
                    'page': 1,
                    'pageSize': 25,
                  },
                  save: (i) async => {},
                  overview: () async => {
                    'sold': 300,
                    'spent': 120,
                    'reversed': 0,
                    'outstanding': 180,
                    'holders': 4,
                    'last30Days': {'sold': 300, 'spent': 120},
                    'topItems': [
                      {
                        'key': 'b',
                        'name': 'Sample b',
                        'sparksSpent': 120,
                        'buyers': 3,
                      },
                    ],
                  },
                  ledger: ({userId, email}) async => {},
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
                  upload: (k, b, n) async => '',
                )),
              ],
              child: MaterialApp(
                theme: theme,
                builder: (c, child) => MediaQuery(
                  data: MediaQuery.of(
                    c,
                  ).copyWith(textScaler: TextScaler.linear(scale)),
                  child: child!,
                ),
                home: Scaffold(body: SparksSkinsScreen(roles: roles)),
              ),
            ),
          );
          await tester.pumpAndSettle();
          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile('goldens/sparks_skins_${tab}_$name$suffix.png'),
          );
        });
      }
    }
  }
}
