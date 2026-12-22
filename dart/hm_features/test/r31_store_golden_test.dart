@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/hm_features.dart';
import 'package:material_ui/material_ui.dart';

/// Goldens for the Pro plan swipe, the Sparks swipe and the avatar tiers, light and dark at 100% and 200% text.
/// The PNGs are generated on Linux in CI: flutter test --update-goldens --tags golden test/r31_store_golden_test.dart
ProductView _p(String id, String kind, int paise, int? days, {int? sparks}) =>
    ProductView(
      id: id,
      kind: kind,
      title: id,
      description: 'Everything in Pro for the length you pick.',
      pricePaise: paise,
      days: days,
      sparks: sparks,
    );

void main() {
  final plans = proPlans([
    _p('m', 'pro', 14900, 30),
    _p('q', 'pro', 39900, 90),
    _p('y', 'pro', 99900, 365),
  ]);
  final packs = [
    _p('s1', 'sparks', 2900, null, sparks: 100),
    _p('s2', 'sparks', 7900, null, sparks: 300),
  ];

  Widget avatars() => Wrap(
    spacing: 16,
    runSpacing: 16,
    children: [
      for (final r in HmRarity.values)
        HmAvatar(
          name: 'Asha K',
          size: 88,
          decor: HmAvatarDecor(
            frame: const [Color(0xFFB8860B), Color(0xFFFFE08A)],
            rarity: r,
          ),
        ),
      for (final pattern in const [
        'gradient',
        'dots',
        'waves',
        'aurora',
        'rays',
      ])
        HmAvatar(
          name: 'Asha K',
          size: 88,
          decor: HmAvatarDecor(
            background: HmAvatarBackground(
              pattern: pattern,
              colors: const [Color(0xFF0F2A3D), Color(0xFF3DDC97)],
            ),
          ),
        ),
    ],
  );

  final screens = <(String, Widget Function())>[
    (
      'pro_plans',
      () => ProPlanCarousel(
        plans: plans,
        selectedKey: 'd90',
        autoRenew: false,
        onPick: (_) {},
        onBuy: (_) {},
      ),
    ),
    (
      'sparks_packs',
      () =>
          SparksShelf(packs: packs, balance: 40, buyingId: null, onBuy: (_) {}),
    ),
    ('avatar_tiers', avatars),
  ];

  for (final (screen, build) in screens) {
    for (final (name, theme) in [
      ('light', HmTheme.light()),
      ('dark', HmTheme.dark()),
    ]) {
      for (final (scale, suffix) in const [(1.0, ''), (2.0, '_200')]) {
        testWidgets('$screen golden ($name$suffix)', (tester) async {
          tester.view.physicalSize = Size(412, scale > 1 ? 2400 : 1400);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            MaterialApp(
              theme: theme,
              home: Builder(
                builder: (c) => MediaQuery(
                  data: MediaQuery.of(c).copyWith(
                    textScaler: TextScaler.linear(scale),
                    // Still frames: nothing moves while the picture is taken.
                    disableAnimations: true,
                  ),
                  child: Scaffold(
                    body: Padding(
                      padding: const EdgeInsets.all(16),
                      child: SingleChildScrollView(child: build()),
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile('goldens/r31_${screen}_$name$suffix.png'),
          );
        });
      }
    }
  }
}
