import 'package:flutter_test/flutter_test.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/src/tracks/tracks.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fakes.dart';

void main() {
  test('no notice when every chosen exam is offered', () {
    expect(pausedExamNotice(const [], const ['CA Foundation']), isNull);
  });

  test('names the exam, what is ready now and what comes later', () {
    final n = pausedExamNotice(
      const ['SSC CGL'],
      const ['TNPSC Group 4', 'CA Foundation'],
    )!;
    expect(n.title, 'SSC CGL is not ready yet');
    expect(
      n.message,
      contains('You can study these now: TNPSC Group 4, CA Foundation.'),
    );
    expect(n.message, contains('We will add more exams later.'));
    expect(n.message, contains('Your progress is saved.'));
  });

  test('several exams read as one sentence', () {
    final n = pausedExamNotice(const ['SSC CGL', 'CTET'], const [])!;
    expect(n.title, 'SSC CGL and CTET are not ready yet');
    expect(n.message, isNot(contains('You can study these now')));
  });

  testWidgets('the exam prompt explains a paused exam', (tester) async {
    final h = Harness();
    h.study
      ..main = null
      ..pausedExamNames = const ['UPSC CSE'];
    await tester.pumpWidget(h.app(const Scaffold(body: ChooseExamPrompt())));
    await tester.pumpAndSettle();
    expect(find.text('UPSC CSE is not ready yet'), findsOneWidget);
    expect(find.text('Choose another exam'), findsOneWidget);
  });

  testWidgets('a learner with no exam still sees the plain prompt', (
    tester,
  ) async {
    final h = Harness();
    h.study.main = null;
    await tester.pumpWidget(h.app(const Scaffold(body: ChooseExamPrompt())));
    await tester.pumpAndSettle();
    expect(find.text('Choose your exam'), findsWidgets);
  });

  testWidgets('the prompt holds at 200% text on a small phone', (tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final h = Harness();
    h.study
      ..main = null
      ..pausedExamNames = const ['Banking: SBI Clerk (Junior Associate)'];
    await tester.pumpWidget(
      h.app(
        const MediaQuery(
          data: MediaQueryData(
            size: Size(360, 780),
            textScaler: TextScaler.linear(2),
          ),
          child: Scaffold(body: ChooseExamPrompt()),
        ),
        theme: HmTheme.light(),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
