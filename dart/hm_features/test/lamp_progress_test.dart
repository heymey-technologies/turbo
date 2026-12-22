import 'package:flutter_test/flutter_test.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/hm_features.dart';
import 'package:material_ui/material_ui.dart';

Widget _app(Widget child, {double scale = 1, double width = 360}) =>
    MaterialApp(
      theme: HmTheme.light(),
      home: MediaQuery(
        data: MediaQueryData(
          size: Size(width, 800),
          textScaler: TextScaler.linear(scale),
        ),
        child: Scaffold(body: SingleChildScrollView(child: child)),
      ),
    );

const _q = QuestionView(
  id: 'q1',
  version: 1,
  topicId: 't',
  stem: 'Which river is longest?',
  options: [
    OptionView(id: 'a', text: 'Cauvery'),
    OptionView(id: 'b', text: 'Ganga'),
  ],
  source: SourceView(citation: 'HeyMey original question'),
);

const _wrong = GradedView(
  questionId: 'q1',
  correct: false,
  correctOptionIds: ['b'],
  chosenOptionIds: ['a'],
  explanation: 'The Ganga is the longest river in India.',
  topicId: 't',
  source: SourceView(citation: 'HeyMey original question'),
);

void main() {
  group('lamp progression', () {
    test('lampBefore steps back one level for a passed check', () {
      expect(
        lampBefore(CheckKind.lit, const HmLampState(lit: true), passed: true),
        HmLampState.unlit,
      );
      expect(
        lampBefore(
          CheckKind.gold,
          const HmLampState(lit: true, gold: true),
          passed: true,
        ),
        const HmLampState(lit: true),
      );
      const same = HmLampState(lit: true);
      expect(lampBefore(CheckKind.lit, same, passed: false), same);
    });

    testWidgets('HmLampAdvance moves from not lit to lit without overflow', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          const HmLampAdvance(
            label: 'This lamp',
            from: HmLampState.unlit,
            to: HmLampState(lit: true),
          ),
          scale: 2,
          width: 200,
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(HmLampFace), findsOneWidget);
      expect(
        tester.widget<HmLampFace>(find.byType(HmLampFace)).state,
        const HmLampState(lit: true),
      );
    });

    testWidgets('HmLampAdvance shows the end state at once with motion off', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: HmTheme.light(),
          home: const MediaQuery(
            data: MediaQueryData(disableAnimations: true),
            child: Scaffold(
              body: HmLampAdvance(
                label: 'This lamp',
                from: HmLampState.unlit,
                to: HmLampState(lit: true, gold: true),
              ),
            ),
          ),
        ),
      );
      expect(
        tester.widget<HmLampFace>(find.byType(HmLampFace)).state,
        const HmLampState(lit: true, gold: true),
      );
    });
  });

  group('answer review', () {
    testWidgets('a wrong answer spells out the right option and why', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(const FeedbackPanel(graded: _wrong, question: _q), scale: 2),
      );
      await tester.pumpAndSettle();
      expect(find.text('B. Ganga'), findsOneWidget);
      expect(find.text(_wrong.explanation), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('lamp sheet order', () {
    test('a lamp that is not lit never leads with Gold', () {
      final labels = [
        for (final a in topicActions(
          next: NextCheck.gold,
          lamp: HmLampState.unlit,
          hasLesson: true,
        ))
          a.label,
      ];
      expect(labels, ['Read the lesson', 'Take the Lit check']);
    });
  });
}
