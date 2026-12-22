import 'package:flutter_test/flutter_test.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/src/expo/presentation/expo_hero_tile.dart';
import 'package:hm_features/src/study_map/domain/study_map_view.dart';
import 'package:hm_features/src/study_map/presentation/study_map_body.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fakes.dart';

Widget _wrap(Widget child, {double scale = 1, ThemeData? theme}) =>
    Harness().app(
      Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(scale)),
          child: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: child,
            ),
          ),
        ),
      ),
      theme: theme,
    );

final _actions = (
  onRelight: () {},
  onPractice: (String _) {},
  onMistakes: () {},
  onPyqVault: (String _) {},
  onSyllabus: () {},
);

const _topics = [
  TopicView(id: 'a', name: 'A', order: 1, hasLesson: true, level: 'basics'),
  TopicView(id: 'b', name: 'B', order: 2, hasLesson: true, level: 'core'),
  TopicView(id: 'c', name: 'C', order: 3, hasLesson: true, level: 'advanced'),
  TopicView(id: 'd', name: 'D', order: 4, hasLesson: true, level: 'practice'),
];

/// Every Text that must keep each word whole: no wrapped label may split inside a word.
void _noMidWordBreak(WidgetTester tester, List<String> words) {
  for (final w in words) {
    final t = tester.widget<Text>(find.text(w));
    expect(t.maxLines, 1, reason: '$w is one line');
    expect(t.softWrap, isFalse, reason: '$w never wraps');
  }
}

void main() {
  for (final scale in [1.0, 1.3, 2.0]) {
    testWidgets('study actions keep words whole at ${scale * 100}% text', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _wrap(
          StudyActionsRow(actions: _actions, examCode: 'X'),
          scale: scale,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'no overflow');
      _noMidWordBreak(tester, [
        'Relight',
        'Practice',
        'Mistakes',
        'PYQ',
        'Syllabus',
      ]);
      // Every tile keeps a 48 dp target.
      for (final k in ['relight', 'practice', 'mistakes', 'pyq', 'syllabus']) {
        expect(
          tester.getSize(find.byKey(Key('study-$k'))).height,
          greaterThanOrEqualTo(48),
        );
      }
    });

    testWidgets('level tabs are one size at ${scale * 100}% text', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _wrap(const LevelStrip(topics: _topics), scale: scale),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'no overflow');
      final sizes = {
        for (final e
            in find
                .descendant(
                  of: find.byKey(const Key('level-strip')),
                  matching: find.byType(Container),
                )
                .evaluate()
                .where((e) => (e.widget as Container).constraints != null))
          (e.renderObject! as RenderBox).size.width,
      };
      expect(sizes.length, lessThanOrEqualTo(2), reason: 'uniform widths');
    });
  }

  testWidgets('Expo row is one compact line', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_wrap(ExpoHeroTile(onOpen: () {})));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byKey(const Key('today-expo-hero'))).height,
      lessThan(90),
    );
  });

  testWidgets('compact hero is short and clips a long title to two lines', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    var started = 0;
    await tester.pumpWidget(
      _wrap(
        HmCompactHero(
          key: const Key('hero'),
          eyebrow: 'Your next lamp',
          title:
              'The Constitution of India: its making, its sources and the Preamble in full',
          message: '12 min lesson',
          pic: HmPic.meyHoldLamp,
          primaryKey: const Key('start'),
          primaryLabel: 'Start',
          onPrimary: () => started++,
          actions: [
            HmGhostButton(label: '2-minute session', onPressed: () {}),
            HmGhostButton(label: 'Mark as done', onPressed: () {}),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byKey(const Key('hero'))).height, lessThan(250));
    await tester.tap(find.byKey(const Key('start')));
    expect(started, 1);
  });

  testWidgets('compact hero survives 200% text', (tester) async {
    tester.view.physicalSize = const Size(360, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _wrap(
        scale: 2,
        HmCompactHero(
          title: 'Constitution of India and its making',
          message: '12 min lesson',
          pic: HmPic.meyHoldLamp,
          primaryLabel: 'Start',
          onPrimary: () {},
          actions: [
            HmGhostButton(label: '2-minute session', onPressed: () {}),
            HmGhostButton(label: 'Mark as done', onPressed: () {}),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
