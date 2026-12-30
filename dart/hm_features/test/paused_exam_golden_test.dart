@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/src/today/presentation/today_tab.dart';
import 'package:hm_features/src/tracks/tracks.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fakes.dart';

/// Today for a learner whose exam is not offered right now, at 100% and 200% text, light and dark. Generate on Linux.
void main() {
  final notice = pausedExamNotice(
    const ['CTET'],
    const [
      'TNPSC Group 4 (including VAO)',
      'TNPSC Group 2',
      'TNPSC Group 2A',
      'TN TET',
      'TNPSC Group 1',
      'SSC CGL',
      'Railway: RRB NTPC',
      'TN TRB BT Assistant',
      'TN TRB PG Assistant',
      'UPSC Civil Services (CSE, including CSAT)',
      'UGC NET',
    ],
  );
  for (final (name, theme) in [
    ('light', HmTheme.light()),
    ('dark', HmTheme.dark()),
  ]) {
    for (final (scale, suffix) in const [(1.0, ''), (2.0, '_200')]) {
      testWidgets('paused exam golden ($name$suffix)', (tester) async {
        tester.view.physicalSize = Size(412, scale > 1 ? 1600 : 915);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          Harness().app(
            Builder(
              builder: (context) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: TextScaler.linear(scale)),
                child: Scaffold(
                  body: TodayBody(
                    today: null,
                    needsExam: true,
                    pausedNotice: notice,
                    onChooseExam: () {},
                    onOpenStudyMap: () {},
                  ),
                ),
              ),
            ),
            theme: theme,
          ),
        );
        // Decode the mascot before the picture is taken; otherwise the first run can miss it.
        await tester.runAsync(() async {
          for (final element in find.byType(Image).evaluate()) {
            await precacheImage((element.widget as Image).image, element);
          }
        });
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'no overflow');
        expect(find.text('CTET is not available right now'), findsOneWidget);
        await expectLater(
          find.byType(Scaffold),
          matchesGoldenFile('goldens/paused_exam_$name$suffix.png'),
        );
      });
    }
  }
}
