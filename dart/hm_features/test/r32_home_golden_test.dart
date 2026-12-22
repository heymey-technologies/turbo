@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/src/expo/presentation/expo_hero_tile.dart';
import 'package:hm_features/src/study_map/domain/study_map_view.dart';
import 'package:hm_features/src/study_map/presentation/study_map_body.dart';
import 'package:hm_features/src/study_map/presentation/lamp_path.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fakes.dart';

/// R32 Today and Study Map pieces at 100% and 200% text, light and dark. Generate on Linux:
/// flutter test --update-goldens --tags golden test/r32_home_golden_test.dart
void main() {
  final themes = [('light', HmTheme.light()), ('dark', HmTheme.dark())];
  const scales = [(1.0, ''), (2.0, '_200')];
  const topics = [
    TopicView(id: 'a', name: 'A', order: 1, hasLesson: true, level: 'basics'),
    TopicView(id: 'b', name: 'B', order: 2, hasLesson: true, level: 'core'),
    TopicView(id: 'c', name: 'C', order: 3, hasLesson: true, level: 'advanced'),
    TopicView(id: 'd', name: 'D', order: 4, hasLesson: true, level: 'practice'),
  ];
  final screens = <(String, Widget)>[
    (
      'hero',
      Column(
        children: [
          HmCompactHero(
            eyebrow: 'Your next lamp',
            title: 'The Constitution of India: its making and its sources',
            message: '12 min lesson',
            pic: HmPic.meyHoldLamp,
            primaryLabel: 'Start',
            onPrimary: () {},
            actions: [
              HmGhostButton(label: '2-minute session', onPressed: () {}),
              HmGhostButton(label: 'Mark as done', onPressed: () {}),
            ],
          ),
          const SizedBox(height: 12),
          ExpoHeroTile(onOpen: () {}),
        ],
      ),
    ),
    (
      'map_header',
      Column(
        children: [
          StudyActionsRow(
            actions: (
              onRelight: () {},
              onPractice: (_) {},
              onMistakes: () {},
              onPyqVault: (_) {},
              onSyllabus: () {},
            ),
            examCode: 'X',
          ),
          const LevelStrip(topics: topics),
          const LampSummary(topics: topics),
        ],
      ),
    ),
  ];
  for (final (screen, widget) in screens) {
    for (final (name, theme) in themes) {
      for (final (scale, suffix) in scales) {
        testWidgets('$screen golden ($name$suffix)', (tester) async {
          tester.view.physicalSize = Size(412, scale > 1 ? 1400 : 700);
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
                    body: SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: widget,
                    ),
                  ),
                ),
              ),
              theme: theme,
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: 'no overflow');
          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile('goldens/r32_${screen}_$name$suffix.png'),
          );
        });
      }
    }
  }
}
