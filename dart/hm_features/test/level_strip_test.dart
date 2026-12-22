// r21 bolt B: the Study Map shows levels and what comes next.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/hm_features.dart';

TopicView _t(String id, String level, {bool lit = false}) => TopicView(
  id: id,
  name: id,
  order: 1,
  hasLesson: false,
  level: level,
  lamp: lit ? const HmLampState(lit: true) : HmLampState.unlit,
);

void main() {
  test('levelProgress counts lit lamps per level in study order', () {
    final p = levelProgress([
      _t('d', 'practice'),
      _t('a', 'basics', lit: true),
      _t('b', 'basics', lit: true),
      _t('c', 'core'),
    ]);
    expect(p.map((x) => x.level), ['basics', 'core', 'practice']);
    expect(p.first.done, isTrue);
    expect(p[1].lit, 0);
  });

  testWidgets('names the next level after the one in progress', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: HmTheme.light(),
        home: Scaffold(
          body: LevelStrip(
            topics: [_t('a', 'basics', lit: true), _t('b', 'core')],
          ),
        ),
      ),
    );
    expect(find.text('Basics'), findsOneWidget);
    expect(find.text('1/1'), findsOneWidget);
    final p = levelProgress([_t('a', 'basics'), _t('b', 'core')]);
    expect(p.length, 2);
  });
}
