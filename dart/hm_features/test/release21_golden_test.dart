@Tags(['golden'])
library;

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/hm_features.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fakes.dart';

/// Release 2.1 goldens: Settings, the Pro screen and the update screens, in light and dark at 100% and 200% text.
/// Regenerate on Linux (CI renders there): flutter test --update-goldens --tags golden test/release21_golden_test.dart
void main() {
  final themes = [('light', HmTheme.light()), ('dark', HmTheme.dark())];
  const scales = [(1.0, ''), (2.0, '_200')];

  // Test fixture only: prices shaped like the seeded catalogue, so the layout can be drawn.
  ProductView product(
    String id,
    String kind,
    int paise,
    int? days, {
    String? badge,
    int? sparks,
    bool recurring = false,
  }) => ProductView(
    id: id,
    kind: kind,
    title: id,
    description: '',
    pricePaise: paise,
    days: days,
    sparks: sparks,
    badge: badge,
    recurring: recurring,
  );
  final catalogue = StoreCatalogue(
    products: [
      product('pro_1m', 'pro', 14900, 30),
      product('pro_3m', 'pro', 39900, 90),
      product('pro_12m', 'pro', 99900, 365, badge: 'Best value'),
      product('pro_sub_1m', 'pro_sub', 14900, 30, recurring: true),
      product('pro_sub_3m', 'pro_sub', 39900, 90, recurring: true),
      product(
        'pro_sub_12m',
        'pro_sub',
        99900,
        365,
        badge: 'Best value',
        recurring: true,
      ),
      product('exam_pass', 'exam_pass', 49900, 365),
      product('sparks_100', 'sparks', 2900, null, sparks: 100),
      product('sparks_300', 'sparks', 7900, null, sparks: 300),
      product('sparks_800', 'sparks', 19900, null, sparks: 800),
    ],
    priceNote: 'The price you see is what you pay.',
    proFeatures: const [
      'Unlimited practice and full mock tests',
      'Full Sunday Report and readiness trend',
      'AI doubt help',
      'Offline study packs',
      'Detailed study statistics',
    ],
    live: false,
  );

  final update = AppUpdate.decide(
    currentVersion: '0.1.0',
    currentBuild: 470000,
    server: {
      'latestVersion': '0.1.0',
      'latestBuild': 482000,
      'softUpdate': true,
      'minBuild': 480000,
      'minVersion': '0.0.0',
      'releaseNotes': 'A new Settings screen and avatars you can change.',
      'downloadUrl': 'https://heymey.app/download/android',
    },
  );

  final screens = <(String, Size, Widget Function(), List<Override>)>[
    ('settings', const Size(412, 1800), () => const SettingsScreen(), []),
    (
      'pro',
      const Size(412, 1900),
      () => const StoreScreen(),
      [
        catalogueProvider.overrideWith((ref) async => catalogue),
        subscriptionProvider.overrideWith(
          (ref) async => SubscriptionView.fromJson(const {
            'plan': 'free',
            'proUntil': null,
            'sparks': 0,
            'purchases': <Object>[],
            'autopay': <Object>[],
          }),
        ),
        proProgressProvider.overrideWith(
          (ref) async => const ProProgress(
            lampsLit: 4,
            lampsTotal: 120,
            focusSecondsThisMonth: 5 * 3600 + 20 * 60,
            studyDaysThisMonth: 3,
            mocksDone: 1,
            accountDays: 6,
            readinessLabel: ReadinessLabelView.building,
            lockedReadinessBars: 2,
          ),
        ),
      ],
    ),
    (
      'update_required',
      const Size(412, 915),
      () => UpdateRequiredScreen(update: update),
      [],
    ),
    (
      'update_sheet',
      const Size(412, 915),
      () => Scaffold(
        body: Align(
          alignment: Alignment.bottomCenter,
          child: UpdateSheet(update: update),
        ),
      ),
      [],
    ),
    (
      'update_steps',
      const Size(412, 915),
      () => Scaffold(
        body: Align(
          alignment: Alignment.bottomCenter,
          child: UpdateSheet(update: update, started: true),
        ),
      ),
      [],
    ),
  ];

  for (final (screen, size, build, overrides) in screens) {
    for (final (name, theme) in themes) {
      for (final (scale, suffix) in scales) {
        testWidgets('$screen golden ($name$suffix)', (tester) async {
          tester.view.physicalSize = Size(
            size.width,
            size.height * (scale > 1 ? 1.8 : 1),
          );
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          final h = Harness(extra: overrides);
          await tester.pumpWidget(
            h.app(
              Builder(
                builder: (context) => MediaQuery(
                  data: MediaQuery.of(
                    context,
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
            matchesGoldenFile('goldens/r21_${screen}_$name$suffix.png'),
          );
        });
      }
    }
  }
}
