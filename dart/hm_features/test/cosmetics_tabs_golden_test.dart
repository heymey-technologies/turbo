@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/hm_features.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fakes.dart';

/// Goldens for the Skins and Backgrounds tabs, the try-on sheet, the side sheet header and the profile header with a
/// background on. Light and dark, 100% and 200% text. PNGs come from CI on Linux:
/// flutter test --update-goldens --tags golden test/cosmetics_tabs_golden_test.dart
const _decor = HmAvatarDecor(
  frame: [Color(0xFFB8860B), Color(0xFFFFE08A)],
  rarity: HmRarity.epic,
  background: HmAvatarBackground(
    pattern: 'waves',
    colors: [Color(0xFF0F2A3D), Color(0xFF3DDC97), Color(0xFF4F8CFF)],
  ),
);

Map<String, dynamic> _i(
  String key,
  String kind,
  String rarity, {
  bool pro = false,
  bool owned = false,
  String rule = 'points',
}) => {
  'key': key,
  'kind': kind,
  'name': key.replaceAll('_', ' '),
  'description': 'A sample item.',
  'rarity': rarity,
  'unlockRule': rule,
  'pricePoints': rule == 'points' ? 150 : null,
  'priceSparks': rule == 'sparks' ? 50 : null,
  'collection': kind == 'background' ? 'waves' : null,
  'palette': ['#0F2A3D', '#3DDC97', '#4F8CFF'],
  'owned': owned,
  'equipped': false,
  'canBuy': !pro && !owned,
  'proOnly': pro,
  'lockedReason': pro ? 'Part of Pro' : null,
};

final _cat = CosmeticCatalogueView.fromJson({
  'items': [
    _i('skin_ember', 'skin', 'epic', rule: 'sparks'),
    _i('theme_ink', 'theme', 'rare'),
    _i('map_hill', 'map_skin', 'common', owned: true),
    _i('bg_waves', 'background', 'epic', pro: true),
    _i('bg_dots', 'background', 'common', owned: true),
  ],
  'points': 200,
  'sparks': 10,
  'level': 3,
  'equipped': <String, String>{},
});

void main() {
  for (final (name, theme) in [
    ('light', HmTheme.light()),
    ('dark', HmTheme.dark()),
  ]) {
    for (final (scale, suffix) in const [(1.0, ''), (2.0, '_200')]) {
      Future<void> pump(
        WidgetTester t,
        Widget child, {
        double height = 2400,
      }) async {
        t.view.physicalSize = Size(412, scale > 1 ? height * 1.6 : height);
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.reset);
        final h = Harness(
          extra: [
            cosmeticsProvider.overrideWith((ref) async => _cat),
            myAvatarDecorProvider.overrideWithValue(_decor),
          ],
        );
        await t.pumpWidget(
          h.app(
            Builder(
              builder: (c) => MediaQuery(
                data: MediaQuery.of(
                  c,
                ).copyWith(textScaler: TextScaler.linear(scale)),
                child: child,
              ),
            ),
            theme: theme,
          ),
        );
        await t.pumpAndSettle();
      }

      for (final tab in ['skins', 'backgrounds']) {
        testWidgets('cosmetics $tab tab ($name$suffix)', (t) async {
          await pump(t, const CosmeticsScreen());
          await t.tap(find.byKey(Key('shelf-$tab')));
          await t.pumpAndSettle();
          expect(t.takeException(), isNull);
          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile('goldens/cosmetics_${tab}_$name$suffix.png'),
          );
        });
      }

      testWidgets('try-on sheet ($name$suffix)', (t) async {
        await pump(t, const CosmeticsScreen());
        await t.tap(find.byKey(const Key('shelf-backgrounds')));
        await t.pumpAndSettle();
        await t.tap(find.byKey(const Key('open-bg_waves')));
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/cosmetics_tryon_$name$suffix.png'),
        );
      });

      testWidgets('side sheet header with a background ($name$suffix)', (
        t,
      ) async {
        await pump(
          t,
          const Scaffold(body: ProfileSideSheet(links: SideSheetLinks())),
          height: 900,
        );
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/side_sheet_bg_$name$suffix.png'),
        );
      });

      testWidgets('profile header with a background ($name$suffix)', (t) async {
        await pump(t, const Scaffold(body: ProfileTab()), height: 1200);
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/profile_bg_$name$suffix.png'),
        );
      });
    }
  }
}
