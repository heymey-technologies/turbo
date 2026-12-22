@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/hm_features.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fakes.dart';

/// Goldens for Skins and frames and the avatar picker, light and dark at 100% and 200% text.
/// Regenerate on Linux: flutter test --update-goldens --tags golden test/cosmetics_golden_test.dart
void main() {
  final catalogue = CosmeticCatalogueView.fromJson({
    'items': [
      for (final (k, kind, rule, owned, eq, buy, reason) in const [
        ('frame_amber_ring', 'frame', 'free', true, true, false, null),
        (
          'frame_neem_leaf',
          'frame',
          'points',
          false,
          false,
          true,
          'Costs 150 Points',
        ),
        (
          'skin_midnight',
          'skin',
          'xp_level',
          false,
          false,
          false,
          'Reach level 10',
        ),
        ('theme_ink', 'theme', 'sparks', false, false, true, 'Costs 50 Sparks'),
        ('map_hill', 'map_skin', 'points', true, false, false, null),
      ])
        {
          'key': k,
          'kind': kind,
          'name': k.replaceAll('_', ' '),
          'description': 'A sample item.',
          'rarity': 'rare',
          'unlockRule': rule,
          'pricePoints': rule == 'points' ? 150 : null,
          'priceSparks': rule == 'sparks' ? 50 : null,
          'palette': ['#2F7D4F', '#9BD3A8'],
          'owned': owned,
          'equipped': eq,
          'canBuy': buy,
          'lockedReason': reason,
        },
    ],
    'points': 200,
    'sparks': 10,
    'level': 3,
    'equipped': {'frame': 'frame_amber_ring'},
  });
  final screens = <(String, Widget Function())>[
    ('cosmetics', () => const CosmeticsScreen()),
    ('avatar_picker', () => const NameScreen()),
  ];
  for (final (screen, build) in screens) {
    for (final (name, theme) in [
      ('light', HmTheme.light()),
      ('dark', HmTheme.dark()),
    ]) {
      for (final (scale, suffix) in const [(1.0, ''), (2.0, '_200')]) {
        testWidgets('$screen golden ($name$suffix)', (tester) async {
          tester.view.physicalSize = Size(412, scale > 1 ? 4200 : 2400);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          final h = Harness(
            extra: [cosmeticsProvider.overrideWith((ref) async => catalogue)],
          );
          await tester.pumpWidget(
            h.app(
              Builder(
                builder: (c) => MediaQuery(
                  data: MediaQuery.of(
                    c,
                  ).copyWith(textScaler: TextScaler.linear(scale)),
                  child: build(),
                ),
              ),
              theme: theme,
            ),
          );
          await tester.pumpAndSettle();
          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile('goldens/avatars_${screen}_$name$suffix.png'),
          );
        });
      }
    }
  }
}
