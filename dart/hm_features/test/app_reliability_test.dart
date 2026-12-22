import 'package:flutter_test/flutter_test.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_features/hm_features.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fakes.dart';

void main() {
  test('passkey failures say what to do', () {
    expect(signInFailureMessage(202, null, 'x'), contains('No passkey'));
    expect(
      signInFailureMessage(302, 'RP ID cannot be validated.', 'x'),
      contains('coming soon'),
    );
    expect(
      signInFailureMessage(302, 'No create options available.', 'x'),
      contains('PIN, pattern or fingerprint'),
    );
    expect(signInFailureMessage(204, 'boom', 'Failed.'), 'Failed.');
  });

  for (final missing in [true, false]) {
    testWidgets(
      'a lesson with no ${missing ? 'published version' : 'body'} offers practice',
      (tester) async {
        var practised = false;
        final h = Harness(
          extra: [
            lessonProvider.overrideWith((ref, id) async {
              if (missing) {
                throw const HmApiException('LESSON_NOT_FOUND', 'No lesson');
              }
              return const LessonView(
                id: 'l',
                topicId: 't',
                title: 'T',
                blocks: [],
                readingMinutes: 1,
                textbookRefs: [],
                citation: 'c',
              );
            }),
          ],
        );
        await tester.pumpWidget(
          h.app(LessonScreen(topicId: 't', onPractise: () => practised = true)),
        );
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        expect(find.byKey(const Key('lesson-empty')), findsOneWidget);
        await tester.tap(find.text('Practice this topic'));
        expect(practised, isTrue);
      },
    );
  }
}
