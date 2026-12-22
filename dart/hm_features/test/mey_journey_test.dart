import 'package:flutter_test/flutter_test.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/hm_features.dart';
import 'package:hm_features/src/study_map/presentation/lamp_path.dart';
import 'package:material_ui/material_ui.dart';

TopicView _t(String id, {bool lit = false}) => TopicView(
  id: id,
  name: 'Topic $id',
  order: 0,
  hasLesson: true,
  lamp: lit ? const HmLampState(lit: true) : HmLampState.unlit,
);

Widget _app(
  List<TopicView> topics, {
  String? restedAt,
  required List<String> rested,
  required List<bool> journey,
}) => MaterialApp(
  theme: HmTheme.light(),
  home: Scaffold(
    body: ListView(
      children: [
        LampPath(
          topics: topics,
          restedAt: restedAt,
          onRested: rested.add,
          onJourney: journey.add,
        ),
      ],
    ),
  ),
);

void main() {
  testWidgets('Mey stands still on the first unlit lamp at first', (t) async {
    final rested = <String>[];
    final journey = <bool>[];
    await t.pumpWidget(
      _app([_t('a'), _t('b'), _t('c')], rested: rested, journey: journey),
    );
    await t.pumpAndSettle();
    expect(rested, ['a']);
    expect(journey, isEmpty);
  });

  testWidgets(
    'after a lamp is lit Mey walks to the next one and the bars hide',
    (t) async {
      final rested = <String>[];
      final journey = <bool>[];
      await t.pumpWidget(
        _app(
          [_t('a', lit: true), _t('b'), _t('c')],
          restedAt: 'a',
          rested: rested,
          journey: journey,
        ),
      );
      await t.pump(const Duration(seconds: 3)); // intro
      await t.pump();
      expect(journey, [true], reason: 'the bars hide when the walk starts');
      await t.pump(const Duration(seconds: 6));
      await t.pump();
      expect(journey, [true, false], reason: 'and return when Mey arrives');
      expect(rested.last, 'b');
    },
  );
}
