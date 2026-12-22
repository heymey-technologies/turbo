// Group and Paper grouping of the Study Map: independent progress per group, flat fallback.
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/hm_features.dart';

TopicView topic(String id, {bool lit = false}) => TopicView(
  id: id,
  name: id,
  order: 1,
  hasLesson: true,
  lamp: lit ? const HmLampState(lit: true) : HmLampState.unlit,
);

SubjectView subject(String name, List<TopicView> t) =>
    SubjectView(code: name, name: name, order: 1, topics: t);

void main() {
  test('reads Group and Paper labels', () {
    expect(groupLabelOf('Group 1: Accounting'), 'Group 1');
    expect(groupLabelOf('Paper II Law'), 'Paper II');
    expect(groupLabelOf('Polity'), isNull);
  });

  test('each group keeps its own progress', () {
    final g = groupSubjects([
      subject('Group 1 Accounting', [topic('a', lit: true), topic('b')]),
      subject('Group 2 Taxation', [topic('c')]),
    ]);
    expect(g.map((x) => x.label), ['Group 1', 'Group 2']);
    expect(g[0].lit, 1);
    expect(g[0].total, 2);
    expect(g[1].lit, 0);
  });

  test('falls back to flat with fewer than two groups', () {
    expect(
      groupSubjects([subject('Group 1 Accounting', []), subject('Polity', [])]),
      isEmpty,
    );
  });
}
