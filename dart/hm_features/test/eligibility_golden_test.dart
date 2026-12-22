import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/hm_features.dart';

import 'support/fakes.dart';

/// Goldens for the eligibility result (§10.6) in the dark (default) and light themes.
/// Uses the default test font, so the images are stable across machines of the same platform.
/// Regenerate with: flutter test --update-goldens test/eligibility_golden_test.dart
void main() {
  for (final (name, theme) in [
    ('dark', HmTheme.dark()),
    ('light', HmTheme.light()),
  ]) {
    testWidgets('eligibility result golden ($name)', (tester) async {
      tester.view.physicalSize = const Size(412, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final h = Harness();
      await tester.pumpWidget(
        h.app(
          Scaffold(
            body: EligibilityResultView(
              result: eligibility(count: 6),
              onOpenLink: (_) {},
              onShare: () {},
              onContinue: () {},
            ),
          ),
          theme: theme,
        ),
      );
      await expectLater(
        find.byType(EligibilityResultView),
        matchesGoldenFile('goldens/eligibility_result_$name.png'),
      );
    });

    testWidgets('eligibility result, mixed ($name)', (tester) async {
      tester.view.physicalSize = const Size(412, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final h = Harness();
      await tester.pumpWidget(
        h.app(
          Scaffold(
            body: EligibilityResultView(
              result: EligibilityView(
                eligibleCount: 1,
                eligible: [exam(1)],
                notEligible: const [
                  ExamFit(
                    code: 'ssc-cgl',
                    name: 'SSC CGL',
                    conductingBody: 'SSC',
                    fitRank: 2,
                    officialUrl: 'https://ssc.gov.in/',
                    reasons: [
                      'The age limit is 32 on 1 August 2026. Your age on that date: 35.',
                    ],
                    eligible: false,
                  ),
                ],
                unchecked: const [
                  UncheckedExam(
                    code: 'tnpsc-group-1',
                    name: 'TNPSC Group 1',
                    conductingBody: 'TNPSC',
                    officialUrl: 'https://www.tnpsc.gov.in/',
                  ),
                ],
                disclaimer: officialConfirmLine,
              ),
              onOpenLink: (_) {},
              onShare: () {},
              onContinue: () {},
              onChangeAnswers: () {},
            ),
          ),
          theme: theme,
        ),
      );
      await expectLater(
        find.byType(EligibilityResultView),
        matchesGoldenFile('goldens/eligibility_result_mixed_$name.png'),
      );
    });
  }
}
