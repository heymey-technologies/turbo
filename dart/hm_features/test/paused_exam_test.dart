import 'package:flutter_test/flutter_test.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/src/tracks/tracks.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fakes.dart';

void main() {
  test('no notice when every chosen exam is offered', () {
    expect(pausedExamNotice(const [], const ['TN TET']), isNull);
  });

  test('names the exam, what is ready now and what comes later', () {
    final n = pausedExamNotice(
      const ['CTET'],
      const ['TNPSC Group 4', 'TN TET'],
    )!;
    expect(n.title, 'CTET is not available right now');
    expect(n.message, contains('You can study TNPSC Group 4 and TN TET now.'));
    expect(n.message, contains('We will add more exams later.'));
    expect(n.message, contains('Your progress is saved.'));
  });

  test('several exams read as one sentence', () {
    final n = pausedExamNotice(const ['NDA', 'CTET'], const [])!;
    expect(n.title, 'NDA and CTET are not available right now');
    expect(n.message, isNot(contains('You can')));
  });

  test('a long list is shortened to a count and three names', () {
    final n = pausedExamNotice(
      const ['CTET'],
      const ['A', 'B', 'C', 'D', 'E'],
    )!;
    expect(
      n.message,
      contains('You can choose from 5 exams now, such as A, B and C.'),
    );
  });

  testWidgets('the exam prompt explains a paused exam', (tester) async {
    final h = Harness();
    h.study
      ..main = null
      ..pausedExamNames = const ['CTET'];
    await tester.pumpWidget(h.app(const Scaffold(body: ChooseExamPrompt())));
    await tester.pumpAndSettle();
    expect(find.text('CTET is not available right now'), findsOneWidget);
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
