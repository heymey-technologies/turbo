import 'package:flutter_test/flutter_test.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/hm_features.dart';
import 'package:material_ui/material_ui.dart';

/// Statement and match-the-following stems put each statement on its own line
/// (docs/content/FOCUS_EXAMS.md, Question standard). The line breaks must survive from the
/// contract JSON into the Text the learner reads.
void main() {
  const stem =
      'Consider the following statements:\n'
      '1. Article 14 applies to every person.\n'
      '2. Article 19 applies to citizens only.\n'
      'Which of the statements given above is/are correct?';

  test('practice and Lit check parsing keeps the line breaks', () {
    final q = questionFromJson({
      'id': 'q1',
      'topicId': 't1',
      'stem': stem,
      'options': [
        {'id': 'a', 'text': '1 only'},
      ],
      'source': {'citation': 'Constitution of India'},
    });
    expect(q.stem, stem);
  });

  test('Expo Challenge parsing keeps the line breaks', () {
    final c = ExpoJson.challenge({
      'challengeId': 'c1',
      'questions': [
        {
          'id': 'q1',
          'stem': stem,
          'options': [
            {'id': 'a', 'text': '1 only'},
          ],
        },
      ],
    });
    expect(c.questions.single.stem, stem);
  });

  testWidgets('the question card shows each statement on its own line', (
    tester,
  ) async {
    final q = questionFromJson({
      'id': 'q1',
      'topicId': 't1',
      'stem': stem,
      'options': [
        {'id': 'a', 'text': '1 only'},
      ],
      'source': {'citation': 'Constitution of India'},
    });
    await tester.pumpWidget(
      MaterialApp(
        theme: HmTheme.light(),
        home: Scaffold(
          body: SingleChildScrollView(
            child: QuestionCard(question: q, chosen: const []),
          ),
        ),
      ),
    );
    final text = tester.widget<Text>(find.text(stem));
    expect(text.data, contains('\n1. Article 14'));
    // Four lines tall at least: the breaks are rendered, not collapsed into one paragraph.
    final h = tester.getSize(find.text(stem)).height;
    final line = (Theme.of(tester.element(find.text(stem))).textTheme.titleMedium!.fontSize!) *
        1.3;
    expect(h, greaterThanOrEqualTo(line * 4 - 1));
  });
}
