import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_desk/hm_desk.dart';

const topic = '0193a000-0000-7000-8000-000000000001';

void main() {
  test('CSV parsing handles quotes, commas and new lines', () {
    final rows = parseCsv('a,"b, c","say ""hi"""\n1,2,"3\n4"\n');
    expect(rows, [
      ['a', 'b, c', 'say "hi"'],
      ['1', '2', '3\n4'],
    ]);
  });

  test('import rows become drafts or list their problems', () {
    final csv = [
      importColumns.join(','),
      '$topic,In which year was the Battle of Adyar?,1740,1744,1746,1750,C,It was fought in 1746 in the First Carnatic War.,3,en,textbook,TN Class 11 History,https://example.gov.in,,,',
      'bad,Short,a,,c,d,E,x,9,en,coaching,,http://x,,,',
    ].join('\n');
    final rows = rowsFromCsv(csv);
    expect(rows, hasLength(2));
    expect(rows[0].problems, isEmpty);
    final draft = rows[0].draft!;
    expect(draft['correctOptionIds'], ['c']);
    expect((draft['source'] as Map)['kind'], 'textbook');
    expect(rows[1].draft, isNull);
    expect(
      rows[1].problems,
      containsAll([
        'topic_id must be a topic id.',
        'Question is too short.',
        'All four options are needed.',
        'correct must be A, B, C or D.',
        'difficulty must be 1 to 5.',
        'source_kind must be pyq, textbook, official or original.',
        'source_title is required.',
        'source_url must start with https://.',
      ]),
    );
  });

  testWidgets('the question editor lists problems before saving', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          deskExamsProvider.overrideWith((ref) async => deskExams),
          studioTopicsProvider.overrideWith(
            (ref, exam) async => [
              {'id': topic, 'name': 'Carnatic Wars', 'subject': 'History'},
            ],
          ),
        ],
        child: MaterialApp(
          theme: HmTheme.dark(),
          home: Scaffold(body: QuestionEditor(onDone: () {})),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('studio-submit')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('studio-problems')), findsOneWidget);
    expect(find.text('• Pick a topic.'), findsOneWidget);
    expect(
      find.text('• Cite the source (title of the paper, textbook or page).'),
      findsOneWidget,
    );
  });
}
