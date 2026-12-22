// PYQ Vault browse: course -> level -> group -> subject -> session, View PDF, Download, answer key, calm empty state.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/hm_features.dart';
import 'package:material_ui/material_ui.dart';

class Opener implements LinkOpener {
  final opened = <String>[];
  @override
  Future<bool> open(String url) async {
    opened.add(url);
    return true;
  }
}

VaultPaper paper(
  String id,
  String title, {
  String kind = 'question_paper',
  String? file,
  String? source,
}) => VaultPaper.fromJson({
  'id': id,
  'title': title,
  'kind': kind,
  'examCode': 'ca',
  'fileUrl': file,
  'sourceUrl': source,
});

Widget host(List<VaultPaper> papers, Opener o, {double scale = 1}) =>
    ProviderScope(
      overrides: [linkOpenerProvider.overrideWithValue(o)],
      child: MaterialApp(
        theme: HmTheme.light(),
        home: MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(scale)),
          child: Scaffold(
            body: SingleChildScrollView(child: PaperLibrary(papers: papers)),
          ),
        ),
      ),
    );

void main() {
  test('parses level, group, subject and session defensively', () {
    final t = parsePaperTitle('CA Inter Group 1 Accounting May 2025');
    expect(t.level, 'Intermediate');
    expect(t.group, 'Group 1');
    expect(t.session, 'May 2025');
    expect(t.subject, 'CA Accounting');
    final flat = parsePaperTitle('Paper without anything', year: 2023);
    expect(flat.group, isNull);
    expect(flat.session, '2023');
  });

  test('a key pairs with its question paper', () {
    final q = paper('1', 'CA Inter Group 1 Accounting May 2025');
    final k = paper(
      '2',
      'CA Inter Group 1 Accounting May 2025 suggested answers',
      kind: 'answer_key',
    );
    final e = pairPapers([q, k]);
    expect(e, hasLength(1));
    expect(e.single.keys.single.id, '2');
  });

  testWidgets('drills down and shows View PDF, Download and the key', (
    tester,
  ) async {
    final o = Opener();
    await tester.pumpWidget(
      host([
        paper(
          '1',
          'CA Inter Group 1 Accounting May 2025',
          file: 'https://f/1.pdf',
        ),
        paper(
          '2',
          'CA Inter Group 1 Accounting May 2025 answer key',
          kind: 'answer_key',
          file: 'https://f/2.pdf',
        ),
        paper(
          '3',
          'CA Inter Group 2 Taxation May 2025',
          file: 'https://f/3.pdf',
        ),
      ], o),
    );
    expect(find.text('Choose a group'), findsOneWidget);
    await tester.tap(find.byKey(const Key('papers-choice-Group 1')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('paper-1-view')), findsOneWidget);
    expect(find.byKey(const Key('key-2-view')), findsOneWidget);
    await tester.tap(find.byKey(const Key('paper-1-download')));
    await tester.pump();
    expect(o.opened, ['https://f/1.pdf']);
    await tester.tap(find.byKey(const Key('papers-back')));
    await tester.pumpAndSettle();
    expect(find.text('Choose a group'), findsOneWidget);
  });

  testWidgets('a paper with no file says so calmly', (tester) async {
    await tester.pumpWidget(host([paper('1', 'CA Final Law 2024')], Opener()));
    expect(find.text(unavailablePaperMessage), findsOneWidget);
  });

  testWidgets('empty vault shows the calm message at 200% text', (
    tester,
  ) async {
    await tester.pumpWidget(host(const [], Opener(), scale: 2));
    expect(find.text(unavailablePaperMessage), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
