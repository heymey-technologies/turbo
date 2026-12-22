import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/hm_features.dart';

import 'support/fakes.dart';
import 'support/plan_fakes.dart';

/// R22 goldens: the guided flow and the shorter My Plan, light and dark, at 100% and 200% text.
/// Canonical on Linux. Regenerate with: flutter test --update-goldens test/guidance_golden_test.dart
void main() {
  final themes = [('light', HmTheme.light()), ('dark', HmTheme.dark())];
  final scales = [('', 1.0), ('_large_text', 2.0)];

  final screens = <(String, Widget Function())>[
    ('how_it_works', () => const HowItWorksScreen()),
    (
      'my_plan_short',
      () => Scaffold(
        body: MyPlanBody(
          days: [
            for (var i = 0; i < 8; i++)
              PlanDayView(
                day: todayDay.add(Duration(days: i)),
                minutes: 30,
                items: [planItem('g$i', dayOffset: i, title: 'Step ${i + 1}')],
              ),
          ],
          onMark: (_, _) {},
          onRebalance: () {},
        ),
      ),
    ),
  ];

  for (final (screen, build) in screens) {
    for (final (themeName, theme) in themes) {
      for (final (suffix, scale) in scales) {
        testWidgets('$screen golden ($themeName$suffix)', (tester) async {
          tester.view.physicalSize = const Size(360, 800);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            Harness().app(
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
            matchesGoldenFile('goldens/${screen}_$themeName$suffix.png'),
          );
        });
      }
    }
  }
}
