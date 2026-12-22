import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/hm_features.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fakes.dart';

/// Goldens for the exam picker (search, group chips, filters, chosen strip, rows grouped by body) with two exams
/// chosen, in light and dark at 100% and 200% text.
/// Regenerate with: flutter test --update-goldens test/track_picker_golden_test.dart
void main() {
  for (final (name, theme) in [
    ('light', HmTheme.light()),
    ('dark', HmTheme.dark()),
  ]) {
    for (final (scale, suffix) in const [(1.0, ''), (2.0, '_200')]) {
      testWidgets('exam picker golden ($name$suffix)', (tester) async {
        tester.view.physicalSize = Size(412, scale > 1 ? 3600 : 1800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final h = Harness();
        h.controller.chooseMainExam('tnpsc-group-4');
        h.controller.toggleOtherExam('ssc-cgl');
        await tester.pumpWidget(
          h.app(
            Builder(
              builder: (c) => MediaQuery(
                data: MediaQuery.of(
                  c,
                ).copyWith(textScaler: TextScaler.linear(scale)),
                child: Scaffold(
                  body: SingleChildScrollView(
                    child: Consumer(
                      builder: (context, ref, _) {
                        final s = ref.watch(onboardingControllerProvider);
                        final ctl = ref.read(
                          onboardingControllerProvider.notifier,
                        );
                        return TrackPicker(
                          main: s.mainExam,
                          others: s.otherExams,
                          onMain: ctl.chooseMainExam,
                          onToggleOther: ctl.toggleOtherExam,
                          onClearMain: ctl.clearMainExam,
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
            theme: theme,
          ),
        );
        // Let the exam pictures decode (asset loading is real async work), then settle.
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 200)),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await expectLater(
          find.byType(Scaffold),
          matchesGoldenFile('goldens/track_picker_$name$suffix.png'),
        );
      });
    }
  }
}
